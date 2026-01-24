from django.shortcuts import render
from rest_framework import viewsets, permissions
from .models import GolfClub, Shot
from .serializers import GolfClubSerializer, ShotSerializer

from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.authtoken.models import Token
from django.contrib.auth.models import User
from google.oauth2 import id_token
from google.auth.transport import requests as google_requests

# Create your views here.
class GolfClubViewSet(viewsets.ModelViewSet):
    # 1. Which data do we want? All clubs.
    queryset = GolfClub.objects.all()
    # 2. How do we translate it? Use the Club Serializer.
    serializer_class = GolfClubSerializer
    # 3. Who can see this? Only logged-in users.
    permission_classes = [permissions.IsAuthenticated]

    def get_queryset(self):
        return GolfClub.objects.filter(user=self.request.user)
    
    def perform_create(self, serializer):
        serializer.save(user=self.request.user)


class ShotViewSet(viewsets.ModelViewSet):
    queryset = Shot.objects.all()
    serializer_class = ShotSerializer
    permission_classes = [permissions.IsAuthenticated]

    # Filter shots to only show ones belonging to the current user's clubs
    def get_queryset(self):
        return Shot.objects.filter(club__user=self.request.user)
    

class GoogleLoginView(APIView):
    permission_classes = [permissions.AllowAny] # Allow anyone to ATTEMPT to log in

    def post(self, request):
        token = request.data.get('token')
        
        if not token:
            return Response({'error': 'No token provided'}, status=400)

        try:
            # 1. Verify the token with Google
            # (Replace "YOUR_IOS_CLIENT_ID" with the actual ID from your Google Cloud Console if you want strict checking, 
            # otherwise simplistic verification works for testing)
            id_info = id_token.verify_oauth2_token(token, google_requests.Request())

            # 2. Get the email from the verified token
            email = id_info['email']
            
            # 3. Find or Create the User in Django
            # We use the email as the username to keep it simple
            user, created = User.objects.get_or_create(username=email, defaults={'email': email})
            
            # 4. Generate a Django Token for this user
            token, _ = Token.objects.get_or_create(user=user)
            
            return Response({'token': token.key, 'user_id': user.pk, 'email': email})

        except ValueError:
            return Response({'error': 'Invalid token'}, status=400)