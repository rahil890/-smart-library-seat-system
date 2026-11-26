
const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');

const Student = require('../models/Student');
const { sendVerificationCode } = require('../config/email');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

const EMAIL_REGEX = /^[a-zA-Z0-9._%+-]+@mnnit\.ac\.in$/;

function hashCode(code) {
  return crypto.createHash('sha256').update(code).digest('hex');
}

function createToken(student) {
  return jwt.sign(
    { sub: student._id.toString() },
    process.env.JWT_SECRET,
    { expiresIn: '7d' }
  );
}

function publicStudent(student) {
  return {
    id: student._id,
    collegeEmail: student.collegeEmail,
    emailVerified: student.emailVerified,
    name: student.name,
    branch: student.branch,
    year: student.year,
    registrationNumber: student.registrationNumber,
    dateOfBirth: student.dateOfBirth,
    profileCompleted: student.profileCompleted,
  };
}

// 1. Register using a college email and password.
router.post('/register', async (req, res) => {
  try {
    const email = String(req.body.collegeEmail || '')
      .trim()
      .toLowerCase();
    const password = req.body.password;

    if (!EMAIL_REGEX.test(email)) {
      return res.status(400).json({
        success: false,
        message: 'Use a valid @mnnit.ac.in email address.',
      });
    }

    if (typeof password !== 'string' || password.length < 5) {
      return res.status(400).json({
        success: false,
        message: 'Password must contain at least 5 characters.',
      });
    }

    if (password.length > 128) {
      return res.status(400).json({
        success: false,
        message: 'Password is too long.',
      });
    }

    const existing = await Student.findOne({ collegeEmail: email });

    if (existing) {
      return res.status(409).json({
        success: false,
        message: 'An account with this email already exists.',
      });
    }

    const passwordHash = await bcrypt.hash(password, 12);
    const code = crypto.randomInt(100000, 1000000).toString();

    const student = await Student.create({
      collegeEmail: email,
      passwordHash,
      emailVerified: false,
      emailVerificationCodeHash: hashCode(code),
      emailVerificationExpiresAt: new Date(Date.now() + 10 * 60 * 1000),
      emailVerificationAttempts: 0,
    });

    try {
      await sendVerificationCode(email, code);
    } catch (emailError) {
      await Student.deleteOne({ _id: student._id });
      console.error('Verification email failed:', emailError.message);

      return res.status(502).json({
        success: false,
        message: 'Could not send verification email. Please try again later.',
      });
    }

    return res.status(201).json({
      success: true,
      message: 'Account created. Check your college email for the OTP.',
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({
        success: false,
        message: 'An account with this email already exists.',
      });
    }

    console.error('Registration error:', error.message);
    return res.status(500).json({
      success: false,
      message: 'Registration failed.',
    });
  }
});

// 2. Verify the email OTP.
router.post('/verify-email', async (req, res) => {
  try {
    const email = String(req.body.collegeEmail || '')
      .trim()
      .toLowerCase();
    const code = String(req.body.code || '').trim();

    if (!EMAIL_REGEX.test(email) || !/^\d{6}$/.test(code)) {
      return res.status(400).json({
        success: false,
        message: 'Enter a valid college email and six-digit OTP.',
      });
    }

    const student = await Student.findOne({ collegeEmail: email })
      .select('+emailVerificationCodeHash +emailVerificationExpiresAt +emailVerificationAttempts');

    if (!student || student.emailVerified) {
      return res.status(400).json({
        success: false,
        message: 'Invalid or expired verification request.',
      });
    }

    if (
      !student.emailVerificationExpiresAt ||
      student.emailVerificationExpiresAt.getTime() <= Date.now() ||
      (student.emailVerificationAttempts || 0) >= 5
    ) {
      return res.status(400).json({
        success: false,
        message: 'OTP expired or attempt limit reached. Request a new code.',
      });
    }

    const submittedHash = hashCode(code);
    const expectedHash = student.emailVerificationCodeHash || '';

    const matches =
      expectedHash.length === submittedHash.length &&
      crypto.timingSafeEqual(
        Buffer.from(expectedHash),
        Buffer.from(submittedHash)
      );

    if (!matches) {
      student.emailVerificationAttempts =
        (student.emailVerificationAttempts || 0) + 1;
      await student.save();

      return res.status(400).json({
        success: false,
        message: 'Incorrect OTP.',
      });
    }

    student.emailVerified = true;
    student.emailVerificationCodeHash = undefined;
    student.emailVerificationExpiresAt = undefined;
    student.emailVerificationAttempts = 0;
    await student.save();

    return res.json({
      success: true,
      message: 'College email verified. You can now log in and create your profile.',
    });
  } catch (error) {
    console.error('Email verification error:', error.message);
    return res.status(500).json({
      success: false,
      message: 'Email verification failed.',
    });
  }
});

// 3. Log in after email verification.
router.post('/login', async (req, res) => {
  try {
    const email = String(req.body.collegeEmail || '')
      .trim()
      .toLowerCase();
    const password = req.body.password;

    const student = await Student.findOne({ collegeEmail: email })
      .select('+passwordHash');

    if (
      !student ||
      typeof password !== 'string' ||
      !(await bcrypt.compare(password, student.passwordHash))
    ) {
      return res.status(401).json({
        success: false,
        message: 'Invalid email or password.',
      });
    }

    if (!student.emailVerified) {
      return res.status(403).json({
        success: false,
        message: 'Verify your college email before logging in.',
      });
    }

    return res.json({
      success: true,
      token: createToken(student),
      student: publicStudent(student),
    });
  } catch (error) {
    console.error('Login error:', error.message);
    return res.status(500).json({
      success: false,
      message: 'Login failed.',
    });
  }
});

// 4. Get the logged-in student's profile.
router.get('/me', authMiddleware, async (req, res) => {
  try {
    const student = await Student.findById(req.studentId);

    if (!student || !student.emailVerified) {
      return res.status(401).json({
        success: false,
        message: 'Student account not found or not verified.',
      });
    }

    return res.json({
      success: true,
      student: publicStudent(student),
    });
  } catch (error) {
    return res.status(500).json({
      success: false,
      message: 'Could not load profile.',
    });
  }
});

// 5. Complete the student profile.
router.patch('/profile', authMiddleware, async (req, res) => {
  try {
    const { name, branch, year, registrationNumber, dateOfBirth } = req.body;

    if (
      typeof name !== 'string' || !name.trim() ||
      typeof branch !== 'string' || !branch.trim() ||
      !Number.isInteger(year) || year < 1 || year > 6 ||
      typeof registrationNumber !== 'string' || !registrationNumber.trim() ||
      typeof dateOfBirth !== 'string' ||
      !/^\d{4}-\d{2}-\d{2}$/.test(dateOfBirth)
    ) {
      return res.status(400).json({
        success: false,
        message: 'Provide name, branch, year, registration number, and DOB (YYYY-MM-DD).',
      });
    }

    const dob = new Date(`${dateOfBirth}T00:00:00.000Z`);

    if (
      Number.isNaN(dob.getTime()) ||
      dob.toISOString().slice(0, 10) !== dateOfBirth ||
      dob.getTime() >= Date.now()
    ) {
      return res.status(400).json({
        success: false,
        message: 'Enter a valid date of birth in the past.',
      });
    }

    const student = await Student.findOne({
      _id: req.studentId,
      emailVerified: true,
    });

    if (!student) {
      return res.status(401).json({
        success: false,
        message: 'Verified student account required.',
      });
    }

    student.name = name.trim();
    student.branch = branch.trim();
    student.year = year;
    student.registrationNumber = registrationNumber.trim().toUpperCase();
    student.dateOfBirth = dob;
    student.profileCompleted = true;

    await student.save();

    return res.json({
      success: true,
      message: 'Student profile saved.',
      student: publicStudent(student),
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({
        success: false,
        message: 'That registration number is already associated with an account.',
      });
    }

    console.error('Profile update error:', error.message);
    return res.status(500).json({
      success: false,
      message: 'Could not save profile.',
    });
  }
});

module.exports = router;
