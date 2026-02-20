package com.bascode.util;

import jakarta.mail.*;
import jakarta.mail.internet.*;

import java.util.Properties;

/**
 * EmailUtil
 *
 * Responsible ONLY for sending emails.
 * Keeps email logic out of servlets.
 */
public class EmailUtil {

    public static void sendVerificationEmail(String toEmail, String code) {

        final String fromEmail = "bakaresamson4@gmail.com";
        final String password = "plgofgqywthzpogw";

        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        Session session = Session.getInstance(props,
            new Authenticator() {
                protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(fromEmail, password);
                }
            }
        );

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(fromEmail));
            message.setRecipients(
                    Message.RecipientType.TO,
                    InternetAddress.parse(toEmail)
            );
            message.setSubject("Email Verification");
            message.setText(
                "Welcome to Online Voting System.\n\n" +
                "Your verification code is: " + code
            );

            Transport.send(message);

        } catch (MessagingException e) {
            throw new RuntimeException("Failed to send verification email", e);
        }
    }
}
