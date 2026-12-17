const menuButton = document.getElementById("menu-toggle");
const menu = document.getElementById("main-navigation");
const menuIcon = menuButton.querySelector("i");

function setMenuOpen(open) {
  menu.classList.toggle("hidden", !open);
  menu.classList.toggle("flex", open);
  menuButton.setAttribute("aria-expanded", String(open));
  menuIcon.classList.toggle("fa-bars", !open);
  menuIcon.classList.toggle("fa-xmark", open);
}

menuButton.addEventListener("click", () => setMenuOpen(menu.classList.contains("hidden")));
menu.querySelectorAll("a").forEach(link => {
  link.addEventListener("click", () => setMenuOpen(false));
});

const portrait = document.getElementById("about-image-toggle");
portrait.addEventListener("click", () => {
  const flipped = portrait.classList.toggle("is-flipped");
  portrait.setAttribute("aria-pressed", String(flipped));
  portrait.setAttribute("aria-label", flipped ? "Show developer illustration" : "Show portrait of Catalin Bota");
});

const resume = document.getElementById("resume-modal");
document.getElementById("view-resume-btn").addEventListener("click", () => resume.showModal());
document.getElementById("close-resume-btn").addEventListener("click", () => resume.close());
