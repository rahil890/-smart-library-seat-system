
const nodemailer = require('nodemailer');

const transporter = nodemailer.createTransport({
  service: 'gmail',
  auth: {
    user: process.env.EMAIL_USER,
    pass: process.env.EMAIL_APP_PASSWORD,
  },
});

async function sendVerificationCode(email, code) {
  await transporter.sendMail({
    from: `"Smart Library" <${process.env.EMAIL_USER}>`,
    to: email,
    subject: 'Smart Library — Verify your college email',
    text: `Your verification code is ${code}. It expires in 10 minutes. Do not share this code with anyone.`,
  });
}

module.exports = { sendVerificationCode };
