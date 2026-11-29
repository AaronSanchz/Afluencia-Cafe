const EMAIL_PATTERN = /^\S+@\S+\.\S+$/;

/** Revisa la forma de un usuario guardado antes de mostrarlo en la API. */
export function isValidStoredUser(user) {
  return Boolean(user)
    && typeof user.nombre === 'string'
    && user.nombre.trim().length >= 2
    && user.nombre.length <= 80
    && typeof user.correo === 'string'
    && EMAIL_PATTERN.test(user.correo)
    && ['cliente', 'administrador'].includes(user.rol)
    && typeof user.activo === 'boolean';
}
