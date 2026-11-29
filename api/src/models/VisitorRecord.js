import mongoose from 'mongoose';

const visitorRecordSchema = new mongoose.Schema(
  {
    usuarioId: { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true, index: true },
    fecha: {
      type: String,
      required: true,
      match: /^\d{4}-\d{2}-\d{2}$/,
      validate: {
        validator(value) {
          const date = new Date(`${value}T12:00:00Z`);
          return !Number.isNaN(date.getTime()) && date.toISOString().slice(0, 10) === value;
        },
        message: 'La fecha no existe en el calendario.'
      }
    },
    hora: {
      type: Number,
      required: true,
      min: 0,
      max: 23,
      validate: { validator: Number.isInteger, message: 'La hora debe ser un numero entero.' }
    },
    personas: {
      type: Number,
      required: true,
      min: 0,
      max: 500,
      validate: { validator: Number.isInteger, message: 'El conteo debe ser un numero entero.' }
    },
    origen: { type: String, enum: ['captura', 'demostracion'], default: 'captura', required: true }
  },
  { timestamps: true, versionKey: false }
);

// Al representar una sola cafeteria, una hora debe tener un conteo total unico.
// Asi dos cuentas no duplican por accidente el mismo flujo de personas.
visitorRecordSchema.index({ fecha: 1, hora: 1 }, { unique: true });

export const VisitorRecord = mongoose.model('VisitorRecord', visitorRecordSchema);
