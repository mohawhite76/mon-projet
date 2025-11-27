import { supabase } from '../config/supabase.js';

export const createReview = async (req, res) => {
  try {
    const { tripId, reviewedUserId, rating, comment } = req.body;
    const reviewerId = req.user.id;

    const { data: trip, error: tripError } = await supabase
      .from('trips')
      .select('*')
      .eq('id', tripId)
      .single();

    if (tripError || !trip) {
      return res.status(404).json({ error: 'Trajet non trouv�' });
    }

    if (trip.driver_id !== reviewedUserId && trip.driver_id !== reviewerId) {
      return res.status(403).json({ error: 'Vous ne pouvez �valuer que les personnes avec qui vous avez partag� un trajet' });
    }

    const { data: booking, error: bookingError } = await supabase
      .from('bookings')
      .select('*')
      .eq('trip_id', tripId)
      .eq('passenger_id', reviewerId)
      .eq('status', 'confirmed')
      .single();

    if (bookingError && trip.driver_id !== reviewerId) {
      return res.status(403).json({ error: 'Vous devez avoir particip� � ce trajet pour laisser un avis' });
    }

    const { data: existingReview, error: checkError } = await supabase
      .from('reviews')
      .select('*')
      .eq('trip_id', tripId)
      .eq('reviewer_id', reviewerId)
      .eq('reviewed_user_id', reviewedUserId)
      .single();

    if (existingReview) {
      return res.status(400).json({ error: 'Vous avez d�j� �valu� cet utilisateur pour ce trajet' });
    }

    const { data: review, error } = await supabase
      .from('reviews')
      .insert([{
        trip_id: tripId,
        reviewer_id: reviewerId,
        reviewed_user_id: reviewedUserId,
        rating,
        comment
      }])
      .select()
      .single();

    if (error) throw error;

    res.status(201).json({ review });
  } catch (error) {
    console.error('Create review error:', error);
    res.status(500).json({ error: 'Erreur lors de la cr�ation de l\'avis' });
  }
};

export const getUserReviews = async (req, res) => {
  try {
    const { userId } = req.params;

    const { data: reviews, error } = await supabase
      .from('reviews')
      .select(`
        *,
        reviewer:reviewer_id(id, first_name, last_name, avatar),
        trip:trip_id(departure, destination, date_time)
      `)
      .eq('reviewed_user_id', userId)
      .order('created_at', { ascending: false });

    if (error) throw error;

    const { data: stats } = await supabase
      .from('reviews')
      .select('rating')
      .eq('reviewed_user_id', userId);

    const avgRating = stats && stats.length > 0
      ? stats.reduce((acc, r) => acc + r.rating, 0) / stats.length
      : 0;

    res.json({
      reviews,
      stats: {
        totalReviews: stats?.length || 0,
        averageRating: Math.round(avgRating * 10) / 10
      }
    });
  } catch (error) {
    console.error('Get user reviews error:', error);
    res.status(500).json({ error: 'Erreur lors de la r�cup�ration des avis' });
  }
};

export const getTripReviews = async (req, res) => {
  try {
    const { tripId } = req.params;

    const { data: reviews, error } = await supabase
      .from('reviews')
      .select(`
        *,
        reviewer:reviewer_id(id, first_name, last_name, avatar),
        reviewed_user:reviewed_user_id(id, first_name, last_name, avatar)
      `)
      .eq('trip_id', tripId)
      .order('created_at', { ascending: false });

    if (error) throw error;

    res.json({ reviews });
  } catch (error) {
    console.error('Get trip reviews error:', error);
    res.status(500).json({ error: 'Erreur lors de la r�cup�ration des avis' });
  }
};

export const deleteReview = async (req, res) => {
  try {
    const { reviewId } = req.params;
    const userId = req.user.id;

    const { data: review, error: fetchError } = await supabase
      .from('reviews')
      .select('*')
      .eq('id', reviewId)
      .single();

    if (fetchError || !review) {
      return res.status(404).json({ error: 'Avis non trouv�' });
    }

    if (review.reviewer_id !== userId) {
      return res.status(403).json({ error: 'Non autoris�' });
    }

    const { error } = await supabase
      .from('reviews')
      .delete()
      .eq('id', reviewId);

    if (error) throw error;

    res.json({ message: 'Avis supprim�' });
  } catch (error) {
    console.error('Delete review error:', error);
    res.status(500).json({ error: 'Erreur lors de la suppression de l\'avis' });
  }
};
