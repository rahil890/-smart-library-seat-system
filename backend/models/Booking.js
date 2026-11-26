
const mongoose = require('mongoose');

const bookingSchema = new mongoose.Schema(
  {
    seatId: {
      type: String,
      required: true,
      index: true,
    },

    // Link the booking to the authenticated student's profile.
    student: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Student',
      required: true,
      index: true,
    },

    // Snapshot of identity details at booking time.
    studentDetails: {
      name: {
        type: String,
        required: true,
        trim: true,
      },
      registrationNumber: {
        type: String,
        required: true,
        trim: true,
        uppercase: true,
      },
    },

    status: {
      type: String,
      enum: [
        'pending_verification',
        'confirmed',
        'expired',
        'cancelled',
      ],
      default: 'pending_verification',
      index: true,
    },

    bookedAt: {
      type: Date,
      default: Date.now,
    },

    expiresAt: {
      type: Date,
      required: true,
      index: true,
    },

    verifiedAt: {
      type: Date,
      default: null,
    },
  },
  { timestamps: true }
);

bookingSchema.index({ seatId: 1, status: 1 });
bookingSchema.index({ student: 1, status: 1 });

module.exports = mongoose.model('Booking', bookingSchema);
