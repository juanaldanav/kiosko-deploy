
// PARCHE-SP-8DIC: la actualizacion de Wansoft (7-dic) recreo los SP y quito parametros
// (spInsOrdenPendiente ya no recibe @HoraAbrir). Antes de cada execute se descartan los
// parametros que el SP ya no declara, asi el mismo puente sirve con o sin la actualizacion.
const _executeOriginal = sql.Request.prototype.execute;
sql.Request.prototype.execute = async function (proc, ...rest) {
  if (typeof proc === 'string' && typeof rest[0] !== 'function') {
    try {
      const r = await new sql.Request(this.parent)
        .input('sp', sql.NVarChar(256), proc)
        .query('SELECT name FROM sys.parameters WHERE object_id = OBJECT_ID(@sp)');
      const acepta = new Set(r.recordset.map(x => x.name.slice(1).toLowerCase()));
      if (acepta.size) {
        for (const k of Object.keys(this.parameters)) {
          if (!acepta.has(k.toLowerCase())) delete this.parameters[k];
        }
      }
    } catch { /* si no se puede leer la firma, se ejecuta como antes */ }
  }
  return _executeOriginal.call(this, proc, ...rest);
};
