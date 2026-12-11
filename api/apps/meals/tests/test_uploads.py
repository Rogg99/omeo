"""Téléversements : création présignée et validation (taille, image, propriétaire, expiration)."""

from __future__ import annotations

import io
from datetime import timedelta
from typing import Any

import pytest
from django.utils import timezone
from PIL import Image

from apps.accounts.models import User
from apps.core import storage
from apps.core.errors import NotFound, ValidationFailed
from apps.meals import services
from apps.meals.models import Upload, UploadKind, UploadStatus

pytestmark = pytest.mark.django_db


def jpeg() -> bytes:
    buffer = io.BytesIO()
    Image.new("RGB", (32, 24), "orange").save(buffer, format="JPEG")
    return buffer.getvalue()


@pytest.fixture
def bucket(monkeypatch: pytest.MonkeyPatch) -> dict[str, bytes]:
    files: dict[str, bytes] = {}
    monkeypatch.setattr(storage, "presign_upload", lambda **kw: {"url": "https://s3.test", "key": kw["key"]})
    monkeypatch.setattr(storage, "head", lambda **kw: {"size": len(files[kw["key"]])} if kw["key"] in files else None)
    monkeypatch.setattr(storage, "read_bytes", lambda **kw: files[kw["key"]])
    monkeypatch.setattr(storage, "put_bytes", lambda **kw: files.__setitem__(kw["key"], kw["data"]))
    monkeypatch.setattr(storage, "delete", lambda **kw: files.pop(kw["key"], None))
    return files


def new_upload(user: User) -> Upload:
    upload, _ = services.create_upload(user=user, kind=UploadKind.MEAL_PHOTO, content_type="image/jpeg", size=1000)
    return upload


def consume(user: User, upload: Upload) -> Upload:
    return services.consume_upload(user=user, upload_id=upload.pk, kind=UploadKind.MEAL_PHOTO)


def error_code(exc: pytest.ExceptionInfo[ValidationFailed], field: str) -> Any:
    return exc.value.errors[field][0]["code"]


class TestCreate:
    def test_rejects_type_and_size(self, user: User, bucket: dict[str, bytes]) -> None:
        with pytest.raises(ValidationFailed):
            services.create_upload(user=user, kind=UploadKind.MEAL_PHOTO, content_type="text/plain", size=10)
        with pytest.raises(ValidationFailed):
            services.create_upload(user=user, kind=UploadKind.MEAL_PHOTO, content_type="image/jpeg", size=0)


class TestConsume:
    def test_valid_image_becomes_ready_and_is_idempotent(self, user: User, bucket: dict[str, bytes]) -> None:
        upload = new_upload(user)
        bucket[upload.storage_key] = jpeg()
        ready = consume(user, upload)
        assert ready.status == UploadStatus.READY
        assert (ready.width, ready.height) == (32, 24)
        assert consume(user, upload).pk == upload.pk

    def test_other_user_is_404(self, user: User, make_user: Any, bucket: dict[str, bytes]) -> None:
        upload = new_upload(user)
        with pytest.raises(NotFound):
            consume(make_user(), upload)

    def test_missing_file(self, user: User, bucket: dict[str, bytes]) -> None:
        with pytest.raises(ValidationFailed) as exc:
            consume(user, new_upload(user))
        assert error_code(exc, "upload_id") == "upload_missing"

    def test_too_large_is_rejected(self, user: User, bucket: dict[str, bytes], settings: Any) -> None:
        upload = new_upload(user)
        bucket[upload.storage_key] = b"x" * 20
        settings.UPLOAD_MAX_BYTES = 10
        with pytest.raises(ValidationFailed) as exc:
            consume(user, upload)
        assert error_code(exc, "upload_id") == "too_large"
        upload.refresh_from_db()
        assert upload.status == UploadStatus.REJECTED
        assert upload.storage_key not in bucket

    def test_not_an_image_is_rejected_then_stays_invalid(self, user: User, bucket: dict[str, bytes]) -> None:
        upload = new_upload(user)
        bucket[upload.storage_key] = b"definitely not an image"
        with pytest.raises(ValidationFailed):
            consume(user, upload)
        with pytest.raises(ValidationFailed) as exc:
            consume(user, upload)
        assert error_code(exc, "upload_id") == "upload_invalid"

    def test_expired(self, user: User, bucket: dict[str, bytes]) -> None:
        upload = new_upload(user)
        Upload.objects.filter(pk=upload.pk).update(expires_at=timezone.now() - timedelta(minutes=1))
        with pytest.raises(ValidationFailed) as exc:
            consume(user, upload)
        assert error_code(exc, "upload_id") == "upload_invalid"
