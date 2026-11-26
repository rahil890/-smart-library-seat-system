
const express = require('express');
const Seat = require('../models/Seat');

const router = express.Router();

// GET /api/seats - Fetch all seats
router.get('/', async (req, res) => {
  try {
    const seats = await Seat.find().sort({
      floor: 1,
      tableId: 1,
      seatName: 1,
    });

    res.json({
      success: true,
      count: seats.length,
      data: seats,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Failed to fetch seats',
    });
  }
});

// GET /api/seats/:seatId - Fetch one seat
router.get('/:seatId', async (req, res) => {
  try {
    const seat = await Seat.findOne({
      seatId: req.params.seatId,
    });

    if (!seat) {
      return res.status(404).json({
        success: false,
        message: 'Seat not found',
      });
    }

    res.json({
      success: true,
      data: seat,
    });
  } catch (error) {
    res.status(500).json({
      success: false,
      message: 'Failed to fetch seat',
    });
  }
});

// POST /api/seats - Create a seat (development only)
router.post('/', async (req, res) => {
  try {
    const seat = await Seat.create(req.body);

    res.status(201).json({
      success: true,
      data: seat,
    });
  } catch (error) {
    if (error.code === 11000) {
      return res.status(409).json({
        success: false,
        message: 'A seat with this seatId already exists',
      });
    }

    if (error.name === 'ValidationError') {
      return res.status(400).json({
        success: false,
        message: error.message,
      });
    }

    res.status(500).json({
      success: false,
      message: 'Failed to create seat',
    });
  }
});

module.exports = router;
