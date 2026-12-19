(function () {
  const toggleBtn = document.getElementById("toggle-sync");
  const topology = document.getElementById("topology");
  const statusEl = document.getElementById("sync-status");

  if (!toggleBtn || !topology || !statusEl) {
    return;
  }

  let syncing = true;

  toggleBtn.addEventListener("click", () => {
    syncing = !syncing;
    topology.classList.toggle("paused", !syncing);
    toggleBtn.setAttribute("aria-pressed", String(syncing));
    toggleBtn.textContent = syncing ? "Pause Preview" : "Resume Preview";
    statusEl.textContent = syncing ? "STATE: SYNCING" : "STATE: PAUSED";
  });
})();
