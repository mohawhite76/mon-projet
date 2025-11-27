import axios from 'axios';
import { calculateDistance } from '../utils/helpers.js';

class MapService {
  async geocode(address) {
    try {
      const response = await axios.get(`${process.env.NOMINATIM_API_URL}/search`, {
        params: {
          q: address,
          format: 'json',
          limit: 5,
          countrycodes: 'fr',
          addressdetails: 1
        },
        headers: {
          'User-Agent': 'KOVO App'
        }
      });

      if (response.data.length === 0) {
        return null;
      }

      return response.data.map(result => ({
        displayName: result.display_name,
        lat: parseFloat(result.lat),
        lng: parseFloat(result.lon),
        address: result.address
      }));
    } catch (error) {
      console.error('Erreur géocodage:', error);
      return null;
    }
  }

  async reverseGeocode(lat, lng) {
    try {
      const response = await axios.get(`${process.env.NOMINATIM_API_URL}/reverse`, {
        params: {
          lat,
          lon: lng,
          format: 'json',
          addressdetails: 1
        },
        headers: {
          'User-Agent': 'KOVO App'
        }
      });

      if (!response.data) {
        return null;
      }

      return {
        displayName: response.data.display_name,
        address: response.data.address
      };
    } catch (error) {
      console.error('Erreur géocodage inverse:', error);
      return null;
    }
  }

  async getRoute(startLat, startLng, endLat, endLng) {
    try {
      const response = await axios.post(
        'https://api.openrouteservice.org/v2/directions/driving-car',
        {
          coordinates: [
            [startLng, startLat],
            [endLng, endLat]
          ]
        },
        {
          headers: {
            'Authorization': process.env.OPENROUTESERVICE_API_KEY,
            'Content-Type': 'application/json'
          }
        }
      );

      const route = response.data.routes[0];
      const distance = route.summary.distance / 1000;
      const duration = route.summary.duration / 60;

      return {
        distance: Math.round(distance * 10) / 10,
        duration: Math.round(duration),
        geometry: route.geometry
      };
    } catch (error) {
      const distance = calculateDistance(startLat, startLng, endLat, endLng);
      const avgSpeed = 60;
      const duration = (distance / avgSpeed) * 60;

      return {
        distance: Math.round(distance * 10) / 10,
        duration: Math.round(duration),
        geometry: null
      };
    }
  }

  async findNearbyTrips(lat, lng, maxDistance = 50) {
    return {
      lat,
      lng,
      radius: maxDistance
    };
  }
}

export default new MapService();
