import { Router } from 'express';
import { authController } from './auth.controller.js';
import { validate } from '../../core/middlewares/validate.js';
import {
  registerSchema,
  loginSchema,
  refreshSchema,
  updateMeSchema,
  changePasswordSchema,
  forgotPasswordSchema,
  verifyResetCodeSchema,
  resetPasswordSchema,
} from './auth.schema.js';
import { authenticate } from '../../core/middlewares/auth.js';

const router = Router();

router.post('/register', validate({ body: registerSchema }), authController.register);
router.post('/login', validate({ body: loginSchema }), authController.login);
router.post('/refresh', validate({ body: refreshSchema }), authController.refresh);
router.post('/logout', validate({ body: refreshSchema }), authController.logout);
router.get('/me', authenticate, authController.me);
router.patch('/me', authenticate, validate({ body: updateMeSchema }), authController.updateMe);
router.post('/change-password', authenticate, validate({ body: changePasswordSchema }), authController.changePassword);

// Forgotten password: OTP code sent to the account's email (rate limited with /api/auth).
router.post('/forgot-password', validate({ body: forgotPasswordSchema }), authController.forgotPassword);
router.post('/verify-reset-code', validate({ body: verifyResetCodeSchema }), authController.verifyResetCode);
router.post('/reset-password', validate({ body: resetPasswordSchema }), authController.resetPassword);

export default router;
