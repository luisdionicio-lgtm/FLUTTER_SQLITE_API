-- Fecha real de pretesis e identificación de tareas procedentes de la API.
SELECT id, title AS tarea, due_date AS vencimiento_iso,
       completed AS completada, api_id
FROM tasks
WHERE title = 'Exposición de pretesis'
   OR title = 'Ensayo de pretesis desde tarea API'
ORDER BY id;
