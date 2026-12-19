const crypto = require('crypto');
const fs = require('fs');
const path = require('path');
const express = require('express');
const multer = require('multer');

const router = express.Router();
const uploadDirectory = path.join(__dirname, '..', 'uploads');
fs.mkdirSync(uploadDirectory, { recursive: true });

const upload = multer({
  storage: multer.diskStorage({
    destination: uploadDirectory,
    filename: (req, file, callback) => {
      callback(null, `${crypto.randomUUID()}.png`);
    },
  }),
  limits: { fileSize: 20 * 1024 * 1024 },
  fileFilter: (req, file, callback) => {
    callback(null, file.mimetype === 'image/png');
  },
});

router.post('/geotag', (req, res, next) => {
  upload.single('photo')(req, res, async (uploadError) => {
    if (uploadError) {
      return res.status(400).json({ error: uploadError.message });
    }
    if (!req.file) {
      return res.status(400).json({ error: 'A PNG photo is required' });
    }

    try {
      const handle = await fs.promises.open(req.file.path, 'r');
      const signature = Buffer.alloc(8);
      try {
        await handle.read(signature, 0, signature.length, 0);
      } finally {
        await handle.close();
      }

      const pngSignature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);
      if (!signature.equals(pngSignature)) {
        await fs.promises.unlink(req.file.path);
        return res.status(400).json({ error: 'Uploaded file is not a valid PNG image' });
      }

      res.status(201).json({
        photoUrl: `${req.protocol}://${req.get('host')}/uploads/${req.file.filename}`,
      });
    } catch (error) {
      next(error);
    }
  });
});

module.exports = router;
