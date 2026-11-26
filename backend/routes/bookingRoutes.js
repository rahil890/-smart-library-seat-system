
const express = require('express');
const mongoose = require('mongoose');

const Booking = require('../models/Booking');
const Seat = require('../models/Seat');
const Student = require('../models/Student');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

const RESERVATION_MINUTES = 15;
const RESERVATION_MS = RESERVATION_MINUTES * 60 * 1000;

// Release reservations whose verification deadline has passed.
async function expirePendingBookings() {
  const now = new Date();

  const expiredBookings = await Booking.find({
    status: 'pending_verification',
    expiresAt: { $lte: now },
  }).select('_id seatId');

  for (const booking of expiredBookings) {
    // Only one process can transition a booking to expired.
    const expired = await Booking.findOneAndUpdate(
      {
        _id: booking._id,
        status: 'pending_verification',
        expiresAt: { $lte: now },
      },
      { $set: { status: 'expired' } },
      { new: true }
    );

    if (!expired) continue;

    // Release only the seat belonging to this booking.
    await Seat.updateOne(
      {
        seatId: expired.seatId,
        currentBookingId: expired._id,
        reservationStatus: 'pending_verification',
      },
      {
        $set: {
          reservationStatus: 'available',
          reservedBy: null,
          currentBookingId: null,
          reservationExpiresAt: null,
        },
      }
    );
  }
}

// All routes below require a valid login token.
router.use(authMiddleware);

// Create a reservation for the logged-in student.
router.post('/', async (req, res) => {
  let reservedSeatId = null;
  const studentObjectId = req.studentId;

  try {
    const { seatId } = req.body;

    if (typeof seatId !== 'string' || !seatId.trim()) {
      return res.status(400).json({
        success: false,
        message: 'A valid seatId is required.',
      });
    }

    await expirePendingBookings();

    const student = await Student.findOne({
      _id: studentObjectId,
      emailVerified: true,
      profileCompleted: true,
    });

    if (!student) {
      return res.status(403).json({
        success: false,
        message: 'Verify your college email and complete your profile before booking.',
      });
    }

    const now = new Date();
    const expiresAt = new Date(now.getTime() + RESERVATION_MS);

    // Atomically claim an available seat.
    const seat = await Seat.findOneAndUpdate(
      {
        seatId: seatId.trim(),
        isBookable: { $ne: false },
        occupancyStatus: { $ne: 'occupied' },
        $or: [
          { reservationStatus: 'available' },
          { reservationStatus: null },
          { reservationStatus: { $exists: false } },
        ],
      },
      {
        $set: {
          reservationStatus: 'pending_verification',
          reservedBy: student._id.toString(),
          reservationExpiresAt: expiresAt,
        },
      },
      { new: true }
    );

    if (!seat) {
      const existingSeat = await Seat.findOne({
        seatId: seatId.trim(),
      });

      if (!existingSeat) {
        return res.status(404).json({
          success: false,
          message: 'Seat not found.',
        });
      }

      return res.status(409).json({
        success: false,
        message: 'Seat is occupied, unavailable, or already reserved.',
      });
    }

    reservedSeatId = seat.seatId;

    const booking = await Booking.create({
      seatId: seat.seatId,
      student: student._id,
      studentDetails: {
        name: student.name,
        registrationNumber: student.registrationNumber,
      },
      status: 'pending_verification',
      bookedAt: now,
      expiresAt,
    });

    seat.currentBookingId = booking._id;
    await seat.save();

    return res.status(201).json({
      success: true,
      message: 'Seat reserved. Verify your identity within 15 minutes.',
      booking: {
        id: booking._id,
        seatId: booking.seatId,
        studentDetails: booking.studentDetails,
        status: booking.status,
        bookedAt: booking.bookedAt,
        expiresAt: booking.expiresAt,
      },
    });
  } catch (error) {
    // Best-effort cleanup if reservation creation partially fails.
    if (reservedSeatId) {
      await Seat.updateOne(
        {
          seatId: reservedSeatId,
          reservedBy: studentObjectId,
          reservationStatus: 'pending_verification',
          currentBookingId: null,
        },
        {
          $set: {
            reservationStatus: 'available',
            reservedBy: null,
            reservationExpiresAt: null,
          },
        }
      ).catch(() => {});
    }

    console.error('Booking creation error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Could not create reservation.',
    });
  }
});

// Return bookings belonging only to the logged-in student.
router.get('/', async (req, res) => {
  try {
    await expirePendingBookings();

    const bookings = await Booking.find({
      student: req.studentId,
    }).sort({ createdAt: -1 }).lean();

    // seatId is a string in Booking, so look up the matching Seat document.
    const seatIds = [...new Set(bookings.map((booking) => booking.seatId))];
    const seats = await Seat.find({ seatId: { $in: seatIds } })
      .select('seatId seatName name location floor tableId')
      .lean();

    const seatById = new Map(seats.map((seat) => [seat.seatId, seat]));

    const bookingsWithSeat = bookings.map((booking) => {
      const seat = seatById.get(booking.seatId);

      return {
        ...booking,
        seat: seat
          ? {
              seatId: seat.seatId,
              seatName: seat.seatName || seat.name || seat.tableId || seat.seatId,
              location: seat.location || seat.floor || '',
            }
          : null,
      };
    });

    return res.json({
      success: true,
      bookings: bookingsWithSeat,
    });
  } catch (error) {
    console.error('Fetch bookings error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Could not fetch bookings.',
    });
  }
});

// Cancel a pending reservation belonging to the logged-in student.
router.patch('/:id/cancel', async (req, res) => {
  try {
    if (!mongoose.isValidObjectId(req.params.id)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid booking ID.',
      });
    }

    await expirePendingBookings();

    const booking = await Booking.findOneAndUpdate(
      {
        _id: req.params.id,
        student: req.studentId,
        status: 'pending_verification',
        expiresAt: { $gt: new Date() },
      },
      { $set: { status: 'cancelled' } },
      { new: true }
    );

    if (!booking) {
      return res.status(404).json({
        success: false,
        message: 'Pending booking not found or it cannot be cancelled.',
      });
    }

    await Seat.updateOne(
      {
        seatId: booking.seatId,
        currentBookingId: booking._id,
        reservationStatus: 'pending_verification',
      },
      {
        $set: {
          reservationStatus: 'available',
          reservedBy: null,
          currentBookingId: null,
          reservationExpiresAt: null,
        },
      }
    );

    return res.json({
      success: true,
      message: 'Reservation cancelled.',
      booking,
    });
  } catch (error) {
    console.error('Booking cancellation error:', error.message);

    return res.status(500).json({
      success: false,
      message: 'Could not cancel reservation.',
    });
  }
});

// Real biometric verification will be integrated with the ESP32 later.
router.post('/:id/verify', async (req, res) => {
  return res.status(501).json({
    success: false,
    message: 'Biometric verification is not integrated yet.',
  });
});

module.exports = { router, expirePendingBookings };
