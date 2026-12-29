"""Routes racine. Toute l'API est sous /api/v1 ; le schéma généré est comparé au contrat en CI (oasdiff)."""

from django.conf import settings
from django.contrib import admin
from django.http import HttpRequest, JsonResponse
from django.urls import include, path
from drf_spectacular.views import SpectacularAPIView, SpectacularSwaggerView

from apps.core.api.views import HealthView

api_v1 = [
    path("health", HealthView.as_view()),
    path("schema/", SpectacularAPIView.as_view(), name="schema"),
    path("", include("apps.accounts.api.urls")),
    path("", include("apps.nutrition.api.urls")),
    path("", include("apps.meals.api.urls")),
    path("", include("apps.activity.api.urls")),
    path("", include("apps.gamification.api.urls")),
    path("", include("apps.content.api.urls")),
    path("", include("apps.blog.api.urls")),
    path("", include("apps.programs.api.urls")),
    path("", include("apps.billing.api.urls")),
    path("", include("apps.notifications.api.urls")),
    path("", include("apps.support.api.urls")),
    path("", include("apps.beta.api.urls")),
    path("", include("apps.annotation.api.urls")),
    path("", include("apps.marketing.api.urls")),
    # Back-office (/admin/*)
    path("", include("apps.core.admin_api.urls")),
    path("", include("apps.accounts.admin_api.urls")),
    path("", include("apps.billing.admin_api.urls")),
    path("", include("apps.support.admin_api.urls")),
    path("", include("apps.beta.admin_api.urls")),
    path("", include("apps.annotation.admin_api.urls")),
    path("", include("apps.marketing.admin_api.urls")),
    path("", include("apps.notifications.admin_api.urls")),
    path("", include("apps.meals.admin_api.urls")),
    path("", include("apps.content.admin_api.urls")),
    path("", include("apps.blog.admin_api.urls")),
]


def _liveness(_request: HttpRequest) -> JsonResponse:
    """/health hors /api/v1 et hors schéma : sonde du conteneur et de deploy.sh, sans authentification."""
    return JsonResponse({"status": "ok"})


urlpatterns = [
    path("health", _liveness),
    path("api/v1/", include(api_v1)),  # type: ignore[arg-type]
]

if settings.ENV != "production":
    api_v1.append(path("docs/", SpectacularSwaggerView.as_view(url_name="schema")))
    # Écrans de modération provisoires de foodscan, jamais exposés en production
    urlpatterns.append(path("django-admin/", admin.site.urls))
