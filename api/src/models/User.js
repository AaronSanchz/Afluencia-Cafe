import mongoose from 'mongoose';

const userSchema = new mongoose.Schema(
  {
    nombre: { type: String, required: true, trim: true, minlength: 2, maxlength: 80 },
    correo: {
      type: String,
      required: true,
      unique: true,
      lowercase: true,
      trim: true,
      match: /^\S+@\S+\.\S+$/
    },
    passwordHash: { type: String, required: true, select: false, match: /^\$2[aby]\$\d{2}\$/ },
    rol: { type: String, enum: ['cliente', 'administrador'], default: 'cliente', required: true },
    activo: { type: Boolean, default: true }
  },
  { timestamps: true, versionKey: false }
);

export const User = mongoose.model('User', userSchema);
