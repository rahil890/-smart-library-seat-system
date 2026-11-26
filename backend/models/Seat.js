
const mongoose = require('mongoose');

const seatSchema = new mongoose.Schema(
  {
    seatId: {
      type: String,
      required: true,
      unique: true,
      trim: true,
    },

    seatName: {
      type: String,
      required: true,
      trim: true,
    },

    floor: {
      type: Number,
      required: true,
      min: 0,
    },

    tableId: {
      type: String,
      required: true,
      trim: true,
    },

    // Physical occupancy, eventually reported by ESP32 sensors.
    occupancyStatus: {
      type: String,
      enum: ['available', 'occupied'],
      default: 'available',
    },

    // Reservation state is separate from physical occupancy.
    reservationStatus: {
      type: String,
      enum: ['available', 'pending_verification', 'occupied'],
      default: 'available',
    },

    reservedBy: {
      type: String,
      default: null,
    },

    currentBookingId: {
      type: mongoose.Schema.Types.ObjectId,
      ref: 'Booking',
      default: null,
    },

    reservationExpiresAt: {
      type: Date,
      default: null,
    },

    isBookable: {
      type: Boolean,
      default: true,
    },

    mapPosition: {
      x: { type: Number, default: null },
      y: { type: Number, default: null },
    },
  },
  {
    timestamps: true,
  }
);

module.exports = mongoose.model('Seat', seatSchema);
