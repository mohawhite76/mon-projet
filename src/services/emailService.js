import SibApiV3Sdk from 'sib-api-v3-sdk';
import brevoClient from '../config/brevo.js';
import { formatDate } from '../utils/helpers.js';

class EmailService {
  async sendVerificationEmail(email, firstName, code) {
    const sendSmtpEmail = new SibApiV3Sdk.SendSmtpEmail();

    sendSmtpEmail.subject = 'Vérifiez votre compte KOVO';
    sendSmtpEmail.to = [{ email, name: firstName }];
    sendSmtpEmail.sender = {
      email: process.env.BREVO_SENDER_EMAIL,
      name: process.env.BREVO_SENDER_NAME
    };
    sendSmtpEmail.htmlContent = `
      <!DOCTYPE html>
      <html>
        <head>
          <style>
            body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { text-align: center; padding: 20px 0; }
            .logo { font-size: 32px; font-weight: bold; }
            .content { background: #f9f9f9; padding: 30px; border-radius: 8px; margin: 20px 0; }
            .code { font-size: 36px; font-weight: bold; letter-spacing: 8px; text-align: center; color: #000; padding: 20px; background: #fff; border-radius: 4px; margin: 20px 0; }
            .footer { text-align: center; color: #666; font-size: 14px; margin-top: 20px; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <div class="logo">KOVO</div>
            </div>
            <div class="content">
              <h2>Bienvenue ${firstName} !</h2>
              <p>Merci de vous être inscrit sur KOVO, la plateforme de covoiturage étudiante.</p>
              <p>Pour activer votre compte, veuillez utiliser le code de vérification suivant :</p>
              <div class="code">${code}</div>
              <p>Ce code est valide pendant 24 heures.</p>
              <p>Si vous n'avez pas créé de compte KOVO, vous pouvez ignorer cet email.</p>
            </div>
            <div class="footer">
              <p>KOVO - Covoiturage étudiant</p>
            </div>
          </div>
        </body>
      </html>
    `;

    try {
      await brevoClient.sendTransacEmail(sendSmtpEmail);
    } catch (error) {
      console.error('Erreur envoi email:', error);
      throw new Error('Erreur lors de l\'envoi de l\'email');
    }
  }

  async sendPasswordResetEmail(email, firstName, resetToken) {
    const resetUrl = `${process.env.FRONTEND_URL}/reset-password?token=${resetToken}`;
    const sendSmtpEmail = new SibApiV3Sdk.SendSmtpEmail();

    sendSmtpEmail.subject = 'Réinitialisation de votre mot de passe KOVO';
    sendSmtpEmail.to = [{ email, name: firstName }];
    sendSmtpEmail.sender = {
      email: process.env.BREVO_SENDER_EMAIL,
      name: process.env.BREVO_SENDER_NAME
    };
    sendSmtpEmail.htmlContent = `
      <!DOCTYPE html>
      <html>
        <head>
          <style>
            body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { text-align: center; padding: 20px 0; }
            .logo { font-size: 32px; font-weight: bold; }
            .content { background: #f9f9f9; padding: 30px; border-radius: 8px; margin: 20px 0; }
            .button { display: inline-block; padding: 12px 30px; background: #000; color: #fff; text-decoration: none; border-radius: 4px; margin: 20px 0; }
            .footer { text-align: center; color: #666; font-size: 14px; margin-top: 20px; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <div class="logo">KOVO</div>
            </div>
            <div class="content">
              <h2>Réinitialisation de mot de passe</h2>
              <p>Bonjour ${firstName},</p>
              <p>Vous avez demandé à réinitialiser votre mot de passe KOVO.</p>
              <p>Cliquez sur le bouton ci-dessous pour créer un nouveau mot de passe :</p>
              <div style="text-align: center;">
                <a href="${resetUrl}" class="button">Réinitialiser mon mot de passe</a>
              </div>
              <p>Ce lien est valide pendant 1 heure.</p>
              <p>Si vous n'avez pas demandé cette réinitialisation, vous pouvez ignorer cet email.</p>
            </div>
            <div class="footer">
              <p>KOVO - Covoiturage étudiant</p>
            </div>
          </div>
        </body>
      </html>
    `;

    try {
      await brevoClient.sendTransacEmail(sendSmtpEmail);
    } catch (error) {
      console.error('Erreur envoi email:', error);
      throw new Error('Erreur lors de l\'envoi de l\'email');
    }
  }

  async sendBookingConfirmation(booking, trip, driver, passenger) {
    const sendSmtpEmail = new SibApiV3Sdk.SendSmtpEmail();

    sendSmtpEmail.subject = 'Réservation confirmée - KOVO';
    sendSmtpEmail.to = [{ email: passenger.email, name: passenger.first_name }];
    sendSmtpEmail.sender = {
      email: process.env.BREVO_SENDER_EMAIL,
      name: process.env.BREVO_SENDER_NAME
    };
    sendSmtpEmail.htmlContent = `
      <!DOCTYPE html>
      <html>
        <head>
          <style>
            body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { text-align: center; padding: 20px 0; }
            .logo { font-size: 32px; font-weight: bold; }
            .content { background: #f9f9f9; padding: 30px; border-radius: 8px; margin: 20px 0; }
            .trip-details { background: #fff; padding: 20px; border-radius: 4px; margin: 20px 0; }
            .detail-row { display: flex; justify-content: space-between; margin: 10px 0; }
            .footer { text-align: center; color: #666; font-size: 14px; margin-top: 20px; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <div class="logo">KOVO</div>
            </div>
            <div class="content">
              <h2>Réservation confirmée !</h2>
              <p>Bonjour ${passenger.first_name},</p>
              <p>Votre réservation a été confirmée avec succès.</p>
              <div class="trip-details">
                <h3>Détails du trajet</h3>
                <div class="detail-row">
                  <span><strong>Départ:</strong></span>
                  <span>${trip.departure}</span>
                </div>
                <div class="detail-row">
                  <span><strong>Destination:</strong></span>
                  <span>${trip.destination}</span>
                </div>
                <div class="detail-row">
                  <span><strong>Date:</strong></span>
                  <span>${formatDate(trip.date_time)}</span>
                </div>
                <div class="detail-row">
                  <span><strong>Prix:</strong></span>
                  <span>${trip.price}€</span>
                </div>
                <div class="detail-row">
                  <span><strong>Conducteur:</strong></span>
                  <span>${driver.first_name} ${driver.last_name}</span>
                </div>
              </div>
              <p>Vous pouvez contacter le conducteur via la messagerie KOVO.</p>
            </div>
            <div class="footer">
              <p>KOVO - Covoiturage étudiant</p>
            </div>
          </div>
        </body>
      </html>
    `;

    try {
      await brevoClient.sendTransacEmail(sendSmtpEmail);
    } catch (error) {
      console.error('Erreur envoi email:', error);
    }
  }

  async sendTripReminder(trip, user) {
    const sendSmtpEmail = new SibApiV3Sdk.SendSmtpEmail();

    sendSmtpEmail.subject = 'Rappel de trajet - KOVO';
    sendSmtpEmail.to = [{ email: user.email, name: user.first_name }];
    sendSmtpEmail.sender = {
      email: process.env.BREVO_SENDER_EMAIL,
      name: process.env.BREVO_SENDER_NAME
    };
    sendSmtpEmail.htmlContent = `
      <!DOCTYPE html>
      <html>
        <head>
          <style>
            body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { text-align: center; padding: 20px 0; }
            .logo { font-size: 32px; font-weight: bold; }
            .content { background: #f9f9f9; padding: 30px; border-radius: 8px; margin: 20px 0; }
            .footer { text-align: center; color: #666; font-size: 14px; margin-top: 20px; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <div class="logo">KOVO</div>
            </div>
            <div class="content">
              <h2>Rappel de trajet</h2>
              <p>Bonjour ${user.first_name},</p>
              <p>Votre trajet ${trip.departure} → ${trip.destination} est prévu pour demain à ${formatDate(trip.date_time)}.</p>
              <p>N'oubliez pas de vérifier les détails et de contacter les autres participants si nécessaire.</p>
            </div>
            <div class="footer">
              <p>KOVO - Covoiturage étudiant</p>
            </div>
          </div>
        </body>
      </html>
    `;

    try {
      await brevoClient.sendTransacEmail(sendSmtpEmail);
    } catch (error) {
      console.error('Erreur envoi email:', error);
    }
  }
}

export default new EmailService();
