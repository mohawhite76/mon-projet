import { supabaseAdmin } from '../config/supabase.js';

class NotificationService {
  async createNotification(userId, type, title, message, metadata = {}) {
    const { data, error } = await supabaseAdmin
      .from('notifications')
      .insert([
        {
          user_id: userId,
          type,
          title,
          message,
          metadata,
          read: false
        }
      ])
      .select()
      .single();

    if (error) {
      console.error('Erreur création notification:', error);
      return null;
    }

    return data;
  }

  async getUserNotifications(userId, page = 1, limit = 20) {
    const offset = (page - 1) * limit;

    const { data, error, count } = await supabaseAdmin
      .from('notifications')
      .select('*', { count: 'exact' })
      .eq('user_id', userId)
      .order('created_at', { ascending: false })
      .range(offset, offset + limit - 1);

    if (error) {
      console.error('Erreur récupération notifications:', error);
      return { notifications: [], total: 0 };
    }

    return {
      notifications: data,
      total: count
    };
  }

  async markAsRead(notificationId, userId) {
    const { error } = await supabaseAdmin
      .from('notifications')
      .update({ read: true })
      .eq('id', notificationId)
      .eq('user_id', userId);

    if (error) {
      console.error('Erreur marquage notification:', error);
      return false;
    }

    return true;
  }

  async markAllAsRead(userId) {
    const { error } = await supabaseAdmin
      .from('notifications')
      .update({ read: true })
      .eq('user_id', userId)
      .eq('read', false);

    if (error) {
      console.error('Erreur marquage notifications:', error);
      return false;
    }

    return true;
  }

  async deleteNotification(notificationId, userId) {
    const { error } = await supabaseAdmin
      .from('notifications')
      .delete()
      .eq('id', notificationId)
      .eq('user_id', userId);

    if (error) {
      console.error('Erreur suppression notification:', error);
      return false;
    }

    return true;
  }

  async getUnreadCount(userId) {
    const { count, error } = await supabaseAdmin
      .from('notifications')
      .select('*', { count: 'exact', head: true })
      .eq('user_id', userId)
      .eq('read', false);

    if (error) {
      console.error('Erreur comptage notifications:', error);
      return 0;
    }

    return count;
  }

  async notifyNewBooking(driverId, passenger, trip) {
    await this.createNotification(
      driverId,
      'booking',
      'Nouvelle réservation',
      `${passenger.first_name} ${passenger.last_name} a réservé votre trajet ${trip.departure} → ${trip.destination}`,
      {
        tripId: trip.id,
        passengerId: passenger.id
      }
    );
  }

  async notifyBookingAccepted(passengerId, driver, trip) {
    await this.createNotification(
      passengerId,
      'booking',
      'Réservation acceptée',
      `${driver.first_name} ${driver.last_name} a accepté votre réservation pour ${trip.departure} → ${trip.destination}`,
      {
        tripId: trip.id,
        driverId: driver.id
      }
    );
  }

  async notifyBookingRejected(passengerId, driver, trip) {
    await this.createNotification(
      passengerId,
      'booking',
      'Réservation refusée',
      `${driver.first_name} ${driver.last_name} a refusé votre réservation pour ${trip.departure} → ${trip.destination}`,
      {
        tripId: trip.id,
        driverId: driver.id
      }
    );
  }

  async notifyNewMessage(recipientId, sender) {
    await this.createNotification(
      recipientId,
      'message',
      'Nouveau message',
      `${sender.first_name} ${sender.last_name} vous a envoyé un message`,
      {
        senderId: sender.id
      }
    );
  }

  async notifyTripReminder(userId, trip) {
    await this.createNotification(
      userId,
      'reminder',
      'Rappel de trajet',
      `Votre trajet ${trip.departure} → ${trip.destination} est prévu demain`,
      {
        tripId: trip.id
      }
    );
  }
}

export default new NotificationService();
