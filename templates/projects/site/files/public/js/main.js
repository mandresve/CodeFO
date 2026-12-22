// Marks the link of the page that is open. The site works without it.
const page = (path) => path.replace(/\/$/, "/index.html");

for (const link of document.querySelectorAll("nav a")) {
  if (page(link.pathname) === page(location.pathname)) link.setAttribute("aria-current", "page");
}
