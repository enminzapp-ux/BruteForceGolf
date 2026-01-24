from rest_framework import serializers
from .models import GolfClub, Shot

class GolfClubSerializer(serializers.ModelSerializer):
    class Meta:
        model = GolfClub
        fields = ['id', 'name', 'club_type']

class ShotSerializer(serializers.ModelSerializer):
    club_name = serializers.ReadOnlyField(source='club.name')

    class Meta:
        model = Shot
        fields = ['id', 'club', 'club_name', 'distance', 'created_at']