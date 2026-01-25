from django.db import models
from django.contrib.auth.models import User
# Create your models here.

class GolfClub(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE)
    name = models.CharField(max_length=50)
    CLUB_TYPES = [
        ('DRIVER', 'Driver'),
        ('WOOD', 'Wood'),
        ('HYBRID', 'Hybrid'),
        ('IRON', 'Iron'),
        ('WEDGE', 'Wedge'),
        ('PUTTER', 'Putter'),
    ]
    club_type = models.CharField(max_length=10, choices=CLUB_TYPES, default='IRON')

    def __str__(self):
        return self.name
    

class Shot(models.Model):
    user = models.ForeignKey(User, on_delete=models.CASCADE, null=True, blank=True)
    club = models.ForeignKey(GolfClub, on_delete=models.CASCADE, related_name='shots')
    distance = models.FloatField()
    date = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"{self.distance} yds - {self.club.name}"