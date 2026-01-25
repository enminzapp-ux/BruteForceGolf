from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import GolfClubViewSet, ShotViewSet, GoogleLoginView

# Create a router and register our viewsets with it.
router = DefaultRouter()
router.register(r'clubs', GolfClubViewSet)
router.register(r'shots', ShotViewSet)

# The API URLs are now determined automatically by the router.
urlpatterns = [
    path('', include(router.urls)),
    path('google-login/', GoogleLoginView.as_view(), name='google-login'),
]