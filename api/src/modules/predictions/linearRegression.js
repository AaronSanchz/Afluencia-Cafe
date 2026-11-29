/** Convierte fecha/hora en variables ciclicas para que 23:00 quede cerca de 00:00. */
function featuresFor(dateText, hour) {
  const weekday = new Date(`${dateText}T12:00:00Z`).getUTCDay();
  const hourAngle = (2 * Math.PI * hour) / 24;
  const weekdayAngle = (2 * Math.PI * weekday) / 7;
  return [
    1,
    Math.sin(hourAngle), Math.cos(hourAngle),
    Math.sin(weekdayAngle), Math.cos(weekdayAngle),
    weekday === 0 || weekday === 6 ? 1 : 0
  ];
}

function predict(features, weights) {
  return features.reduce((sum, value, index) => sum + value * weights[index], 0);
}

function meanAbsoluteError(rows, predictor) {
  if (rows.length === 0) return null;
  const total = rows.reduce((sum, row) => sum + Math.abs(row.personas - predictor(row)), 0);
  return Number((total / rows.length).toFixed(2));
}

/** Entrena regresion lineal supervisada por descenso de gradiente. */
function fit(rows) {
  const featureRows = rows.map((row) => featuresFor(row.fecha, row.hora));
  const weights = Array(featureRows[0].length).fill(0);
  weights[0] = rows.reduce((sum, row) => sum + row.personas, 0) / rows.length;

  // Las variables ciclicas tienen escala cercana a 1, por eso el paso es estable.
  const learningRate = 0.08;
  for (let epoch = 0; epoch < 2500; epoch += 1) {
    const gradients = Array(weights.length).fill(0);
    for (let rowIndex = 0; rowIndex < rows.length; rowIndex += 1) {
      const error = predict(featureRows[rowIndex], weights) - rows[rowIndex].personas;
      featureRows[rowIndex].forEach((value, featureIndex) => {
        gradients[featureIndex] += (2 / rows.length) * error * value;
      });
    }
    weights.forEach((weight, index) => {
      weights[index] = weight - learningRate * gradients[index];
    });
  }
  return weights;
}

/**
 * Separa por tiempo (no al azar), compara contra el promedio de entrenamiento
 * y devuelve la prediccion solo si el conjunto alcanza un minimo didactico.
 */
export function trainAndPredict(records, target) {
  const ordered = [...records].sort((a, b) =>
    a.fecha.localeCompare(b.fecha) || a.hora - b.hora
  );
  if (ordered.length < 30) {
    return { ready: false, minimum: 30, available: ordered.length };
  }

  const splitIndex = Math.max(20, Math.floor(ordered.length * 0.8));
  const training = ordered.slice(0, splitIndex);
  const validation = ordered.slice(splitIndex);
  if (validation.length < 5) {
    return { ready: false, minimum: 30, available: ordered.length };
  }

  const weights = fit(training);
  const regressionMae = meanAbsoluteError(validation, (row) =>
    Math.max(0, predict(featuresFor(row.fecha, row.hora), weights))
  );
  // Esta referencia solo conoce el promedio historico de la hora a predecir.
  const averagesByHour = new Map();
  for (const row of training) {
    const values = averagesByHour.get(row.hora) ?? [];
    values.push(row.personas);
    averagesByHour.set(row.hora, values);
  }
  const overallMean = training.reduce((sum, row) => sum + row.personas, 0) / training.length;
  const baselineMae = meanAbsoluteError(validation, (row) => {
    const values = averagesByHour.get(row.hora) ?? [];
    return values.length ? values.reduce((sum, value) => sum + value, 0) / values.length : overallMean;
  });
  const forecast = Math.max(0, Math.round(predict(featuresFor(target.fecha, target.hora), weights)));

  return {
    ready: true,
    forecast,
    metrics: {
      mae: regressionMae,
      baselineMae,
      validationRecords: validation.length,
      trainingRecords: training.length,
      improvedOnBaseline: regressionMae <= baselineMae
    },
    variables: ['hora del dia', 'dia de la semana', 'si es fin de semana'],
    note: 'Modelo lineal de demostracion. La metrica depende de los datos almacenados.'
  };
}
