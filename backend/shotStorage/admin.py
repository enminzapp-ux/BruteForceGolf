from django.contrib import admin
from .models import GolfClub, Shot

# This line creates a nice table view for Shots so you can see details in the list
class ShotAdmin(admin.ModelAdmin):
    list_display = ('user', 'club', 'distance', 'date')
    list_filter = ('user', 'club')

# This registers them so they appear on the main page
admin.site.register(GolfClub)
admin.site.register(Shot, ShotAdmin)
