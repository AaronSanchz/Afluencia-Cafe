export function notFound(req, res) {
  res.status(404).json({ mensaje: 'La ruta solicitada no existe.' });
}

export function handleError(error, req, res, next) {
  console.error(error);
  if (error?.code === 11000) {
    return res.status(409).json({ mensaje: 'Ya existe un conteo para esa cafeteria, fecha y hora.' });
  }
  if (error?.name === 'ValidationError' || error?.name === 'CastError') {
    return res.status(400).json({ mensaje: 'Los datos enviados no cumplen el formato esperado.' });
  }
  res.status(500).json({ mensaje: 'Ocurrio un error interno.' });
}
