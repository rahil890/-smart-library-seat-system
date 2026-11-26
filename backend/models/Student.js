
const mongoose = require('mongoose');

const studentSchema = new mongoose.Schema(
  {
    collegeEmail: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
      match: /^[a-zA-Z0-9._%+-]+@mnnit\.ac\.in$/,
    },

    passwordHash: {
      type: String,
      required: true,
      select: false,
    },

    emailVerified: {
      type: Boolean,
      default: false,
    },

    emailVerificationCodeHash: {
      type: String,
      select: false,
    },

    emailVerificationExpiresAt: {
      type: Date,
      select: false,
    },

    emailVerificationAttempts: {
        type: Number,
        default: 0,
        select: false,
    },

    name: {
      type: String,
      trim: true,
      default: null,
    },

    branch: {
      type: String,
      trim: true,
      default: null,
    },

    year: {
      type: Number,
      min: 1,
      max: 6,
      default: null,
    },

    registrationNumber: {
      type: String,
      trim: true,
      uppercase: true,
      sparse: true,
      unique: true,
    },

    dateOfBirth: {
      type: Date,
      default: null,
    },

    profileCompleted: {
      type: Boolean,
      default: false,
    },
  },
  { timestamps: true }
);

module.exports = mongoose.model('Student', studentSchema);
