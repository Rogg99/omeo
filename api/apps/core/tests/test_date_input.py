"""Champs `format: date` : le client Dart généré envoie une date-heure ISO."""

from datetime import date

import pytest
from rest_framework import serializers


class _Form(serializers.Serializer[dict[str, date]]):
    day = serializers.DateField()


@pytest.mark.parametrize(
    "raw",
    [
        "1995-06-15",
        "1995-06-15T00:00:00.000",
        "1995-06-15T00:00:00",
        "1995-06-15T00:00:00.000Z",
        "1995-06-15T00:00:00+01:00",
    ],
)
def test_date_accepts_iso_date_and_datetime(raw: str) -> None:
    form = _Form(data={"day": raw})
    assert form.is_valid(), form.errors
    assert form.validated_data["day"] == date(1995, 6, 15)


@pytest.mark.parametrize("raw", ["15/06/1995", "1995-13-01", "hier"])
def test_date_rejects_other_formats(raw: str) -> None:
    assert not _Form(data={"day": raw}).is_valid()
