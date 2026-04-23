const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const { v4: uuidv4 } = require('uuid');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const admin = require('firebase-admin');
const sgMail = require('@sendgrid/mail');
const serviceAccount = require('./firebase-service-account.json'); // You'll need to add this file

// Configure SendGrid
sgMail.setApiKey(process.env.SENDGRID_API_KEY || 'your-sendgrid-api-key');

const app = express();
const PORT = process.env.PORT || 5000;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Initialize Firebase Admin
let firebaseAvailable = false;
try {
  admin.initializeApp({
    credential: admin.credential.cert(serviceAccount),
    projectId: 'foodrescue-app-demo' // Replace with your project ID
  });
  console.log('Firebase Admin initialized successfully');
  firebaseAvailable = true;
} catch (error) {
  console.error('Firebase Admin initialization failed:', error);
  console.log('Running with mock data only');
}

// Firebase services (only if available)
let db, auth, messaging;
if (firebaseAvailable) {
  db = admin.firestore();
  auth = admin.auth();
  messaging = admin.messaging();
}

// Email service functions
async function sendEmail(to, subject, html) {
  try {
    const msg = {
      to: to,
      from: 'noreply@foodrescue.com', // Replace with your verified sender
      subject: subject,
      html: html,
    };

    await sgMail.send(msg);
    console.log('Email sent successfully to:', to);
    return true;
  } catch (error) {
    console.error('Error sending email:', error);
    return false;
  }
}

async function sendDonationRequestEmail(restaurantEmail, ngoName, donationTitle) {
  const subject = 'New Donation Request - FoodRescue';
  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
      <h2 style="color: #2E7D32;">New Donation Request</h2>
      <p>Dear Restaurant Owner,</p>
      <p>You have received a new donation request from <strong>${ngoName}</strong> for:</p>
      <div style="background-color: #f5f5f5; padding: 15px; border-radius: 5px; margin: 20px 0;">
        <h3 style="margin: 0; color: #2E7D32;">${donationTitle}</h3>
      </div>
      <p>Please check your FoodRescue app to review and respond to this request.</p>
      <p>Thank you for your contribution to reducing food waste!</p>
      <br>
      <p>Best regards,<br>FoodRescue Team</p>
    </div>
  `;

  return await sendEmail(restaurantEmail, subject, html);
}

async function sendWelcomeEmail(email, name) {
  const subject = 'Welcome to FoodRescue!';
  const html = `
    <div style="font-family: Arial, sans-serif; max-width: 600px; margin: 0 auto;">
      <h2 style="color: #2E7D32;">Welcome to FoodRescue, ${name}!</h2>
      <p>Thank you for joining our mission to reduce food waste and help those in need.</p>
      <p>With FoodRescue, you can:</p>
      <ul>
        <li>Connect with restaurants and NGOs in your area</li>
        <li>Share surplus food donations</li>
        <li>Request food donations for your organization</li>
        <li>Make a real difference in your community</li>
      </ul>
      <p>Get started by logging into the app and exploring available donations!</p>
      <br>
      <p>Best regards,<br>FoodRescue Team</p>
    </div>
  `;

  return await sendEmail(email, subject, html);
}

// Notification functions
async function sendPushNotification(fcmToken, title, body, data = {}) {
  if (!firebaseAvailable || !messaging) {
    console.log('Firebase not available, simulating push notification');
    return true; // Simulate success
  }

  try {
    const message = {
      token: fcmToken,
      notification: {
        title: title,
        body: body,
      },
      data: data,
    };

    const response = await messaging.send(message);
    console.log('Push notification sent successfully:', response);
    return true;
  } catch (error) {
    console.error('Error sending push notification:', error);
    return false;
  }
}

// In-memory data storage (for demo purposes)
let users = [
  {
    id: 'rest001',
    name: 'Green Spoon Restaurant',
    email: 'green@spoon.com',
    password: bcrypt.hashSync('demo123', 10),
    role: 'restaurant',
    phone: '+1234567890',
    address: 'Connaught Place, New Delhi',
    verified: true,
    createdAt: new Date()
  },
  {
    id: 'ngo001',
    name: 'Helping Hands NGO',
    email: 'contact@helpinghands.org',
    password: bcrypt.hashSync('demo123', 10),
    role: 'ngo',
    phone: '+1234567891',
    address: 'Rajouri Garden, New Delhi',
    verified: true,
    createdAt: new Date()
  },
  {
    id: 'admin001',
    name: 'Admin User',
    email: 'admin@foodrescue.com',
    password: bcrypt.hashSync('demo123', 10),
    role: 'admin',
    verified: true,
    createdAt: new Date()
  }
];

let donations = [
  {
    id: 'don001',
    title: 'Fresh Vegetable Platter',
    description: 'Mixed vegetables from today\'s harvest',
    quantity: 25,
    foodType: 'Vegetables',
    pickupTime: '2:00 PM - 4:00 PM',
    address: 'Connaught Place, New Delhi',
    imageUrl: 'https://via.placeholder.com/300x200?text=Vegetables',
    status: 'available',
    donorId: 'rest001',
    donorName: 'Green Spoon Restaurant',
    latitude: 28.6315,
    longitude: 77.2167,
    createdAt: new Date()
  },
  {
    id: 'don002',
    title: 'Veg Meals for 20',
    description: 'Rice, dal, vegetables and roti',
    quantity: 20,
    foodType: 'Meals',
    pickupTime: '6:00 PM - 8:00 PM',
    address: 'Rajouri Garden, New Delhi',
    imageUrl: 'https://via.placeholder.com/300x200?text=Veg+Meals',
    status: 'available',
    donorId: 'rest001',
    donorName: 'Green Spoon Restaurant',
    latitude: 28.6460,
    longitude: 77.1235,
    createdAt: new Date()
  },
  {
    id: 'don003',
    title: 'Bread Loaves',
    description: 'Fresh bread from local bakery',
    quantity: 15,
    foodType: 'Bakery',
    pickupTime: '10:00 AM - 12:00 PM',
    address: 'Lajpat Nagar, New Delhi',
    imageUrl: 'https://via.placeholder.com/300x200?text=Bread',
    status: 'available',
    donorId: 'rest001',
    donorName: 'Green Spoon Restaurant',
    latitude: 28.5700,
    longitude: 77.2433,
    createdAt: new Date()
  }
];

let notifications = [];
let messages = [];

// Authentication middleware
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'Access token required' });
  }

  jwt.verify(token, 'your-secret-key', (err, user) => {
    if (err) {
      return res.status(403).json({ error: 'Invalid token' });
    }
    req.user = user;
    next();
  });
};

// Auth routes
app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password, role } = req.body;

    // For demo purposes, still using mock users
    // In production, this would verify with Firebase Auth
    const user = users.find(u => u.email === email && u.role === role);
    if (!user) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword) {
      return res.status(401).json({ error: 'Invalid credentials' });
    }

    const token = jwt.sign(
      { id: user.id, email: user.email, role: user.role },
      'your-secret-key',
      { expiresIn: '24h' }
    );

    res.json({
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
        phone: user.phone,
        address: user.address,
        verified: user.verified
      },
      token
    });
  } catch (error) {
    res.status(500).json({ error: 'Login failed' });
  }
});

app.post('/api/auth/register', async (req, res) => {
  try {
    const { name, email, password, role } = req.body;

    const existingUser = users.find(u => u.email === email);
    if (existingUser) {
      return res.status(400).json({ error: 'User already exists' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const newUser = {
      id: `${role}${Date.now()}`,
      name,
      email,
      password: hashedPassword,
      role,
      phone: '',
      address: '',
      verified: false,
      createdAt: new Date()
    };

    users.push(newUser);

    const token = jwt.sign(
      { id: newUser.id, email: newUser.email, role: newUser.role },
      'your-secret-key',
      { expiresIn: '24h' }
    );

    res.status(201).json({
      user: {
        id: newUser.id,
        name: newUser.name,
        email: newUser.email,
        role: newUser.role,
        phone: newUser.phone,
        address: newUser.address,
        verified: newUser.verified
      },
      token
    });
  } catch (error) {
    res.status(500).json({ error: 'Registration failed' });
  }
});

// User routes
app.get('/api/users', (req, res) => {
  res.json(users.map(u => ({
    id: u.id,
    name: u.name,
    email: u.email,
    role: u.role,
    phone: u.phone,
    address: u.address,
    verified: u.verified
  })));
});

app.get('/api/users/:id', (req, res) => {
  const user = users.find(u => u.id === req.params.id);
  if (!user) {
    return res.status(404).json({ error: 'User not found' });
  }
  res.json({
    id: user.id,
    name: user.name,
    email: user.email,
    role: user.role,
    phone: user.phone,
    address: user.address,
    verified: user.verified
  });
});

// Donation routes
app.get('/api/donations', (req, res) => {
  res.json(donations);
});

app.get('/api/donations/available', (req, res) => {
  const available = donations.filter(d => d.status === 'available');
  res.json(available);
});

app.get('/api/donations?donorId=:donorId', (req, res) => {
  const donorDonations = donations.filter(d => d.donorId === req.query.donorId);
  res.json(donorDonations);
});

app.get('/api/donations/requested?ngoId=:ngoId', (req, res) => {
  // For demo, return all pending donations as requested
  const requested = donations.filter(d => d.status === 'pending');
  res.json(requested);
});

app.post('/api/donations', (req, res) => {
  const newDonation = {
    id: `don${Date.now()}`,
    ...req.body,
    status: 'available',
    createdAt: new Date()
  };
  donations.push(newDonation);
  res.status(201).json(newDonation);
});

app.put('/api/donations/:id/status', (req, res) => {
  const donation = donations.find(d => d.id === req.params.id);
  if (!donation) {
    return res.status(404).json({ error: 'Donation not found' });
  }
  donation.status = req.body.status;
  res.json(donation);
});

app.put('/api/donations/:id', (req, res) => {
  const donation = donations.find(d => d.id === req.params.id);
  if (!donation) {
    return res.status(404).json({ error: 'Donation not found' });
  }
  Object.assign(donation, req.body);
  res.json(donation);
});

app.delete('/api/donations/:id', (req, res) => {
  const index = donations.findIndex(d => d.id === req.params.id);
  if (index === -1) {
    return res.status(404).json({ error: 'Donation not found' });
  }
  donations.splice(index, 1);
  res.status(204).send();
});

// Statistics
app.get('/api/statistics', (req, res) => {
  const stats = {
    totalRestaurants: users.filter(u => u.role === 'restaurant').length,
    totalNGOs: users.filter(u => u.role === 'ngo').length,
    totalDonations: donations.length,
    totalRequests: donations.filter(d => d.status === 'pending').length
  };
  res.json(stats);
});

// NGO-specific routes

// Get NGO profile
app.get('/api/ngo/profile/:id', (req, res) => {
  const ngo = users.find(u => u.id === req.params.id && u.role === 'ngo');
  if (!ngo) {
    return res.status(404).json({ error: 'NGO not found' });
  }
  res.json({
    id: ngo.id,
    name: ngo.name,
    email: ngo.email,
    phone: ngo.phone,
    address: ngo.address,
    verified: ngo.verified,
    description: ngo.description || '',
    registrationNumber: ngo.registrationNumber || '',
    contactPerson: ngo.contactPerson || '',
    createdAt: ngo.createdAt
  });
});

// Update NGO profile
app.put('/api/ngo/profile/:id', (req, res) => {
  const ngoIndex = users.findIndex(u => u.id === req.params.id && u.role === 'ngo');
  if (ngoIndex === -1) {
    return res.status(404).json({ error: 'NGO not found' });
  }
  
  const ngo = users[ngoIndex];
  
  // Update allowed fields
  if (req.body.name) ngo.name = req.body.name;
  if (req.body.phone) ngo.phone = req.body.phone;
  if (req.body.address) ngo.address = req.body.address;
  if (req.body.description) ngo.description = req.body.description;
  if (req.body.contactPerson) ngo.contactPerson = req.body.contactPerson;
  if (req.body.registrationNumber) ngo.registrationNumber = req.body.registrationNumber;
  
  users[ngoIndex] = ngo;
  
  res.json({
    id: ngo.id,
    name: ngo.name,
    email: ngo.email,
    phone: ngo.phone,
    address: ngo.address,
    verified: ngo.verified,
    description: ngo.description || '',
    registrationNumber: ngo.registrationNumber || '',
    contactPerson: ngo.contactPerson || ''
  });
});

// Get NGO donation history (completed donations)
app.get('/api/ngo/history/:ngoId', (req, res) => {
  const ngoDonations = donations.filter(d => 
    d.requestedBy === req.params.ngoId && 
    (d.status === 'completed' || d.status === 'collected')
  );
  res.json(ngoDonations);
});

// Get NGO statistics
app.get('/api/ngo/statistics/:ngoId', (req, res) => {
  const ngoDonations = donations.filter(d => d.requestedBy === req.params.ngoId);
  
  const stats = {
    totalRequests: ngoDonations.length,
    pendingRequests: ngoDonations.filter(d => d.status === 'pending').length,
    collectedDonations: ngoDonations.filter(d => d.status === 'collected').length,
    completedDonations: ngoDonations.filter(d => d.status === 'completed').length,
    totalItemsReceived: ngoDonations
      .filter(d => d.status === 'completed' || d.status === 'collected')
      .reduce((sum, d) => sum + d.quantity, 0)
  };
  
  res.json(stats);
});

// Register NGO (public endpoint for NGO registration)
app.post('/api/ngo/register', async (req, res) => {
  try {
    const { name, email, password, phone, address, description, registrationNumber, contactPerson } = req.body;
    
    // Check if email already exists
    const existingUser = users.find(u => u.email === email);
    if (existingUser) {
      return res.status(400).json({ error: 'Email already registered' });
    }
    
    const hashedPassword = await bcrypt.hash(password, 10);
    const newNgo = {
      id: `ngo${Date.now()}`,
      name,
      email,
      password: hashedPassword,
      role: 'ngo',
      phone: phone || '',
      address: address || '',
      description: description || '',
      registrationNumber: registrationNumber || '',
      contactPerson: contactPerson || '',
      verified: false, // NGOs need verification
      createdAt: new Date()
    };
    
    users.push(newNgo);
    
    // Generate token
    const token = jwt.sign(
      { id: newNgo.id, email: newNgo.email, role: newNgo.role },
      'your-secret-key',
      { expiresIn: '24h' }
    );
    
    res.status(201).json({
      user: {
        id: newNgo.id,
        name: newNgo.name,
        email: newNgo.email,
        role: newNgo.role,
        phone: newNgo.phone,
        address: newNgo.address,
        verified: newNgo.verified
      },
      token
    });
  } catch (error) {
    res.status(500).json({ error: 'Registration failed' });
  }
});

// Get all NGOs (for admin)
app.get('/api/ngos', (req, res) => {
  const ngos = users.filter(u => u.role === 'ngo').map(ngo => ({
    id: ngo.id,
    name: ngo.name,
    email: ngo.email,
    phone: ngo.phone,
    address: ngo.address,
    verified: ngo.verified,
    description: ngo.description || '',
    registrationNumber: ngo.registrationNumber || '',
    contactPerson: ngo.contactPerson || '',
    createdAt: ngo.createdAt
  }));
  res.json(ngos);
});

// Verify NGO (admin only)
app.put('/api/ngo/verify/:id', (req, res) => {
  const ngo = users.find(u => u.id === req.params.id && u.role === 'ngo');
  if (!ngo) {
    return res.status(404).json({ error: 'NGO not found' });
  }
  
  ngo.verified = req.body.verified || true;
  
  res.json({
    id: ngo.id,
    name: ngo.name,
    email: ngo.email,
    verified: ngo.verified
  });
});

// Notifications
app.get('/api/notifications', (req, res) => {
  const { userId } = req.query;
  const userNotifications = notifications.filter(n => n.userId === userId);
  res.json(userNotifications);
});

app.put('/api/notifications/:id/read', (req, res) => {
  const notification = notifications.find(n => n.id === req.params.id);
  if (!notification) {
    return res.status(404).json({ error: 'Notification not found' });
  }
  notification.isRead = true;
  res.json(notification);
});

// Messages
app.get('/api/messages', (req, res) => {
  const { userId } = req.query;
  const userMessages = messages.filter(m =>
    m.senderId === userId || m.receiverId === userId
  );
  res.json(userMessages);
});

app.post('/api/messages', (req, res) => {
  const newMessage = {
    id: uuidv4(),
    ...req.body,
    createdAt: new Date(),
    isRead: false
  };
  messages.push(newMessage);
  res.status(201).json(newMessage);
});

app.put('/api/messages/:id/read', (req, res) => {
  const message = messages.find(m => m.id === req.params.id);
  if (!message) {
    return res.status(404).json({ error: 'Message not found' });
  }
  message.isRead = true;
  res.json(message);
});

// Notification endpoints
app.post('/api/notifications/send', async (req, res) => {
  try {
    const { fcmToken, title, body, data } = req.body;

    if (!fcmToken || !title || !body) {
      return res.status(400).json({ error: 'Missing required fields: fcmToken, title, body' });
    }

    const success = await sendPushNotification(fcmToken, title, body, data || {});
    if (success) {
      res.json({ success: true, message: 'Notification sent successfully' });
    } else {
      res.status(500).json({ error: 'Failed to send notification' });
    }
  } catch (error) {
    console.error('Error sending notification:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Email endpoints
app.post('/api/emails/send', async (req, res) => {
  try {
    const { to, subject, html } = req.body;

    if (!to || !subject || !html) {
      return res.status(400).json({ error: 'Missing required fields: to, subject, html' });
    }

    const success = await sendEmail(to, subject, html);
    if (success) {
      res.json({ success: true, message: 'Email sent successfully' });
    } else {
      res.status(500).json({ error: 'Failed to send email' });
    }
  } catch (error) {
    console.error('Error sending email:', error);
    res.status(500).json({ error: 'Internal server error' });
  }
});

// Test endpoints for demo
app.post('/api/test/notification', async (req, res) => {
  try {
    const { fcmToken } = req.body;

    if (!fcmToken) {
      return res.status(400).json({ error: 'FCM token required' });
    }

    const success = await sendPushNotification(
      fcmToken,
      'Test Notification',
      'This is a test notification from FoodRescue',
      { type: 'test' }
    );

    res.json({
      success,
      message: success ? 'Test notification sent' : 'Failed to send test notification'
    });
  } catch (error) {
    res.status(500).json({ error: 'Test notification failed' });
  }
});

app.post('/api/test/email', async (req, res) => {
  try {
    const { email } = req.body;

    if (!email) {
      return res.status(400).json({ error: 'Email address required' });
    }

    const success = await sendEmail(
      email,
      'Test Email - FoodRescue',
      '<h2>Test Email</h2><p>This is a test email from FoodRescue.</p>'
    );

    res.json({
      success,
      message: success ? 'Test email sent' : 'Failed to send test email'
    });
  } catch (error) {
    res.status(500).json({ error: 'Test email failed' });
  }
});

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});