const functions = require('firebase-functions');
const admin = require('firebase-admin');
const nodemailer = require('nodemailer');

admin.initializeApp();

// Gmail setup - App password yahan dalna
const transporter = nodemailer.createTransport({
    service: 'gmail',
    auth: {
        user: 'fareehan506@gmail.com',
        pass: 'mwvm bcwh ldnz arcy'  // <-- CHANGE THIS
    }
});

// Har 5 minute mein reminder check karega
exports.sendReminders = functions.pubsub
    .schedule('every 5 minutes')
    .onRun(async (context) => {
        console.log('Checking reminders at:', new Date().toISOString());
        
        const now = new Date();
        const fiveMinutesLater = new Date(now.getTime() + 5 * 60000);
        
        try {
            const remindersSnapshot = await admin.firestore()
                .collection('reminders')
                .where('scheduledTime', '<=', fiveMinutesLater)
                .where('sent', '==', false)
                .get();
            
            if (remindersSnapshot.empty) {
                console.log('No reminders to send');
                return null;
            }
            
            console.log(`Found ${remindersSnapshot.size} reminder(s)`);
            
            for (const doc of remindersSnapshot.docs) {
                const reminder = doc.data();
                
                // User ki email fetch karo
                const userDoc = await admin.firestore()
                    .collection('users')
                    .doc(reminder.userId)
                    .get();
                
                const userEmail = userDoc.data()?.email;
                
                if (!userEmail) {
                    console.log(`No email for user: ${reminder.userId}`);
                    continue;
                }
                
                // Email bhejo
                await transporter.sendMail({
                    from: '"GreenGuard 🌱" <fareehan506@gmail.com>',
                    to: userEmail,
                    subject: `🌿 ${reminder.plantName || 'Plant'} Care Reminder`,
                    html: `
                        <div style="font-family: Arial, sans-serif; padding: 20px;">
                            <h2 style="color: #2e7d32;">🌱 GreenGuard Reminder</h2>
                            <p><strong>Time to care for your ${reminder.plantName || 'plant'}!</strong></p>
                            <p>${reminder.message || 'Check your plant\'s health and water if needed.'}</p>
                            <hr>
                            <p style="color: #666;">💚 Open GreenGuard app to log your plant\'s health today.</p>
                        </div>
                    `
                });
                
                console.log(`Email sent to: ${userEmail}`);
                
                // Mark as sent
                await doc.ref.update({
                    sent: true,
                    sentAt: admin.firestore.FieldValue.serverTimestamp()
                });
            }
        } catch (error) {
            console.error('Error:', error);
        }
        
        return null;
    });