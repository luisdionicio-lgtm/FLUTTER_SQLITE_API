-- Consulta local de la copia del Motorola en SQLite Explorer.
-- completed: 0 = pendiente, 1 = completada. api_id identifica el origen REST.
SELECT id, title AS tarea, category AS categoria,
       priority AS prioridad, completed AS completada, api_id
FROM tasks
WHERE title LIKE '%pretesis%'
   OR title LIKE 'Trabajo final del%'
ORDER BY id;
