 /*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */


import jakarta.mail.*;
import jakarta.mail.internet.*;

import java.util.Properties;

public class EmailSender {

    public static void main(String args[]) {
        new EmailSender().sendMail("dksk1725@gmail.com", "Harmful ingredients with excess quantity detected");
    }

    public void sendMail(String id, String content) {
        // SMTP Server configuration
       try {
          

        String host = "smtp.gmail.com";
        final String username = ""; // Your email
        final String appPassword = ""; // Gmail app password

        // Recipient email
        String to = id;

        // Properties for the mail session
        Properties props = new Properties();
                    
props.put("mail.smtp.auth", "true");
props.put("mail.smtp.ssl.protocols", "TLSv1.2"); // Force TLS 1.2
props.put("mail.smtp.starttls.required", "true");
props.put("mail.smtp.starttls.enable", "true");
props.put("mail.smtp.host", "smtp.gmail.com");
props.put("mail.smtp.port", "587"); // Use 587 for TLS


       

        // Create a Session object to represent a mail session
        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(username, appPassword);
            }
        });

       

            // Create a default MimeMessage object
            Message message = new MimeMessage(session);

            // Set From: header field
            message.setFrom(new InternetAddress(username));

            // Set To: header field
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to));

            // Set Subject: header field
            message.setSubject("⚠️ Harmful Ingredient Detected");

            // Set the actual message content
            message.setText(content);

            // Send the message
            Transport.send(message);

            System.out.println("✅ Email sent successfully to " + to);


        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("❌ Error while sending email: " + e.getMessage());
        }
       
    }
}
