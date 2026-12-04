(() => {
  "use strict";

  const exercises = Array.from(document.querySelectorAll(".sql-exercise[data-exercise-id]"));
  if (!exercises.length) return;

  const storageKey = "bazy-danych-php-2026:sql30:viewed-solutions:v1";
  const validId = /^(0[1-9]|[12][0-9]|30)$/;

  function readStored() {
    try {
      const saved = JSON.parse(localStorage.getItem(storageKey) || "[]");
      return Array.isArray(saved) ? saved.filter(id => typeof id === "string" && validId.test(id)) : [];
    } catch {
      return [];
    }
  }

  const viewed = new Set(readStored());

  function showMarks() {
    for (const exercise of exercises) {
      if (!viewed.has(exercise.dataset.exerciseId)) continue;
      exercise.classList.add("sql-exercise--viewed");
      const label = exercise.querySelector(".sql-exercise__viewed");
      if (label) label.hidden = false;
    }
  }

  function remember(id) {
    for (const savedId of readStored()) viewed.add(savedId);
    viewed.add(id);
    showMarks();
    try {
      localStorage.setItem(storageKey, JSON.stringify(Array.from(viewed).sort()));
    } catch {
      // Przy zablokowanym zapisie oznaczenie pozostaje do końca tej wizyty.
    }
  }

  for (const exercise of exercises) {
    const solution = exercise.querySelector("details[data-sql-solution]");
    if (!solution) continue;
    solution.addEventListener("toggle", () => {
      if (solution.open) remember(exercise.dataset.exerciseId);
    });
    if (solution.open) remember(exercise.dataset.exerciseId);
  }

  window.addEventListener("storage", event => {
    if (event.key !== storageKey) return;
    for (const id of readStored()) viewed.add(id);
    showMarks();
  });

  showMarks();
})();
