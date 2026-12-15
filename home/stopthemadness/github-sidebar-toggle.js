// GitHub: floating button that hides/shows the right sidebar on issues and PRs.
// StopTheMadness Pro → github.com → Code → Custom JavaScript (paste this file).
(() => {
  if (window !== window.top || document.getElementById("stm-sidebar-toggle")) return;

  const KEY = "stm-sidebar-hidden";
  const root = document.documentElement;
  const ISSUE = '[class*="contentAndSidebarWrapper"] > [class*="metadataSidebar"]';
  const PR_PANE = '[class*="prc-PageLayout-PaneWrapper"]:has(> #pr-conversation-sidebar)';
  const PR_CONTENT =
    '[class*="prc-PageLayout-PageLayoutContent"]:has(> [class*="prc-PageLayout-PaneWrapper"] > #pr-conversation-sidebar) > [class*="prc-PageLayout-ContentWrapper"]';

  // Style and button live on <html>, outside the <head>/<body> Turbo swaps on navigation.
  const style = document.createElement("style");
  style.textContent = `
    html:not(:has(${ISSUE}, #pr-conversation-sidebar)) #stm-sidebar-toggle { display: none; }
    html.stm-sidebar-hidden :is(${ISSUE}, ${PR_PANE}) { display: none !important; }
    html.stm-sidebar-hidden ${PR_CONTENT},
    html.stm-sidebar-hidden ${PR_CONTENT} > [class*="prc-PageLayout-Content"] { max-width: none !important; }
    #stm-sidebar-toggle { position: fixed; right: 16px; bottom: 16px; z-index: 100; }
  `;

  // Octicons sidebar-collapse-16 / sidebar-expand-16; built with the DOM API since GitHub enforces Trusted Types.
  const ICONS = {
    collapse: [
      "M6.823 7.823a.25.25 0 0 1 0 .354l-2.396 2.396A.25.25 0 0 1 4 10.396V5.604a.25.25 0 0 1 .427-.177Z",
      "M1.75 0h12.5C15.216 0 16 .784 16 1.75v12.5A1.75 1.75 0 0 1 14.25 16H1.75A1.75 1.75 0 0 1 0 14.25V1.75C0 .784.784 0 1.75 0ZM1.5 1.75v12.5c0 .138.112.25.25.25H9.5v-13H1.75a.25.25 0 0 0-.25.25ZM11 14.5h3.25a.25.25 0 0 0 .25-.25V1.75a.25.25 0 0 0-.25-.25H11Z",
    ],
    expand: [
      "m4.177 7.823 2.396-2.396A.25.25 0 0 1 7 5.604v4.792a.25.25 0 0 1-.427.177L4.177 8.177a.25.25 0 0 1 0-.354Z",
      "M0 1.75C0 .784.784 0 1.75 0h12.5C15.216 0 16 .784 16 1.75v12.5A1.75 1.75 0 0 1 14.25 16H1.75A1.75 1.75 0 0 1 0 14.25Zm1.75-.25a.25.25 0 0 0-.25.25v12.5c0 .138.112.25.25.25H9.5v-13Zm12.5 13a.25.25 0 0 0 .25-.25V1.75a.25.25 0 0 0-.25-.25H11v13Z",
    ],
  };
  const NS = "http://www.w3.org/2000/svg";
  const svg = document.createElementNS(NS, "svg");
  svg.setAttribute("viewBox", "0 0 16 16");
  svg.setAttribute("width", "16");
  svg.setAttribute("height", "16");
  svg.setAttribute("fill", "currentColor");
  svg.setAttribute("aria-hidden", "true");
  const paths = [0, 1].map(() => svg.appendChild(document.createElementNS(NS, "path")));

  const btn = document.createElement("button");
  btn.id = "stm-sidebar-toggle";
  btn.type = "button";
  btn.className = "btn"; // Primer button, so it follows GitHub's theme
  btn.append(svg);

  const set = (hidden) => {
    root.classList.toggle("stm-sidebar-hidden", hidden);
    localStorage.setItem(KEY, hidden ? "1" : "");
    ICONS[hidden ? "expand" : "collapse"].forEach((d, i) => paths[i].setAttribute("d", d));
    btn.title = hidden ? "Show sidebar" : "Hide sidebar";
    btn.setAttribute("aria-label", btn.title);
  };
  btn.addEventListener("click", () => set(!root.classList.contains("stm-sidebar-hidden")));

  set(localStorage.getItem(KEY) === "1");
  root.append(style, btn);
})();
