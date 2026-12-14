document.querySelector("[data-sidebar-toggle]")?.addEventListener("click", () => document.body.classList.toggle("sidebar-open"));

function createChart(elementId, labels, values, color, type = "bar") {
    const canvas = document.getElementById(elementId);
    if (!canvas || typeof Chart === "undefined") return;
    new Chart(canvas, { type, data: { labels, datasets: [{ data: values, backgroundColor: color, borderColor: color, borderWidth: 1, borderRadius: type === "bar" ? 6 : 0, maxBarThickness: 46 }] }, options: { responsive: true, maintainAspectRatio: false, plugins: { legend: { display: false } }, scales: type === "bar" ? { y: { beginAtZero: true, ticks: { precision: 0 }, grid: { color: "#eef1f4" } }, x: { grid: { display: false } } } : {} } });
}

/*
 * base.html once bu dosyayi, ardindan sayfaya ozel Chart.js ve veri kodunu yukler.
 * Bu nedenle grafikleri window.load olayinda baslatiriz; o ana kadar Chart.js ve
 * SQL Server'dan gelen window.dashboardChartData/window.reportChartData hazirdir.
 */
window.addEventListener("load", () => {
    if (window.dashboardChartData) {
        createChart("eventTypeChart", window.dashboardChartData.eventTypes.labels, window.dashboardChartData.eventTypes.values, "#c83d3d");
        createChart("regionChart", window.dashboardChartData.regions.labels, window.dashboardChartData.regions.values, "#25496b");
    }
    if (window.reportChartData) {
        createChart("reportEventTypeChart", window.reportChartData.eventTypes.labels, window.reportChartData.eventTypes.values, "#c83d3d");
        createChart("reportRegionChart", window.reportChartData.regions.labels, window.reportChartData.regions.values, "#25496b");
    }
});
