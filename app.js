function toggleSidebar() {
  var sidebar = document.getElementById("sidebarNav");
  if (sidebar) {
    sidebar.classList.toggle("open");
  }
}

function confirmDelete(label) {
  return window.confirm("Are you sure you want to delete this " + label + "?");
}

function onMonthChange(selectEl, baseUrl) {
  if (selectEl && selectEl.value) {
    window.location.href = baseUrl + "?month=" + encodeURIComponent(selectEl.value);
  }
}
