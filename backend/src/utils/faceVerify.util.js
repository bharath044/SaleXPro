/**
 * Face Verification Utility
 * Uses face-api.js for comparing employee selfie with registered photo.
 *
 * ⚠️  OPTIONAL FEATURE — requires extra install on Windows:
 * Step 1: Install GTK from https://github.com/tschoonj/GTK-for-Windows-Runtime-Environment-Installer
 * Step 2: npm install @vladmandic/face-api canvas
 *
 * Without these, face check is SKIPPED (attendance still works normally).
 */

const path = require('path');
const fs = require('fs');

let faceapi;
let modelsLoaded = false;

/**
 * Load face-api.js models (call once on startup)
 */
const loadModels = async () => {
  if (modelsLoaded) return;
  try {
    // Dynamic import for face-api.js (requires canvas + tfjs-node)
    faceapi = require('@vladmandic/face-api');
    const { Canvas, Image, ImageData } = require('canvas');
    faceapi.env.monkeyPatch({ Canvas, Image, ImageData });

    const modelsPath = path.join(__dirname, '../../models/face');
    await faceapi.nets.ssdMobilenetv1.loadFromDisk(modelsPath);
    await faceapi.nets.faceLandmark68Net.loadFromDisk(modelsPath);
    await faceapi.nets.faceRecognitionNet.loadFromDisk(modelsPath);
    modelsLoaded = true;
    console.log('✅ Face recognition models loaded');
  } catch (err) {
    console.warn('⚠️  Face-api.js not available. Install: npm install @vladmandic/face-api canvas');
  }
};

/**
 * Compare two face images
 * @param {string} knownImagePath - Path to employee's registered photo
 * @param {string} unknownImagePath - Path to selfie taken during attendance
 * @returns {Promise<{match: boolean, distance: number, confidence: string}>}
 */
const compareFaces = async (knownImagePath, unknownImagePath) => {
  if (!modelsLoaded || !faceapi) {
    // Fallback: skip face check if models not loaded
    return { match: true, distance: 0, confidence: 'skipped', skipped: true };
  }

  try {
    const { createCanvas, loadImage } = require('canvas');

    const img1 = await loadImage(knownImagePath);
    const img2 = await loadImage(unknownImagePath);

    const canvas1 = createCanvas(img1.width, img1.height);
    const canvas2 = createCanvas(img2.width, img2.height);
    canvas1.getContext('2d').drawImage(img1, 0, 0);
    canvas2.getContext('2d').drawImage(img2, 0, 0);

    const desc1 = await faceapi
      .detectSingleFace(canvas1)
      .withFaceLandmarks()
      .withFaceDescriptor();

    const desc2 = await faceapi
      .detectSingleFace(canvas2)
      .withFaceLandmarks()
      .withFaceDescriptor();

    if (!desc1 || !desc2) {
      return { match: false, distance: 1, confidence: 'no_face_detected' };
    }

    const distance = faceapi.euclideanDistance(desc1.descriptor, desc2.descriptor);
    const THRESHOLD = 0.5; // Lower = stricter
    const match = distance < THRESHOLD;

    return {
      match,
      distance: +distance.toFixed(4),
      confidence: match
        ? distance < 0.3 ? 'high' : 'medium'
        : 'low',
    };
  } catch (err) {
    console.error('Face comparison error:', err.message);
    return { match: true, distance: 0, confidence: 'error_skipped', skipped: true };
  }
};

/**
 * Check if a single image contains a detectable face
 */
const detectFace = async (imagePath) => {
  if (!modelsLoaded || !faceapi) return { detected: true, skipped: true };
  try {
    const { createCanvas, loadImage } = require('canvas');
    const img = await loadImage(imagePath);
    const canvas = createCanvas(img.width, img.height);
    canvas.getContext('2d').drawImage(img, 0, 0);
    const detection = await faceapi.detectSingleFace(canvas);
    return { detected: !!detection, score: detection?.score };
  } catch {
    return { detected: true, skipped: true };
  }
};

module.exports = { loadModels, compareFaces, detectFace };
