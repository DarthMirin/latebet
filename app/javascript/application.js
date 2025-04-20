import "@hotwired/turbo-rails";
import { Turbo } from "@hotwired/turbo-rails";

if (process.env.NODE_ENV === "development") {
  console.log("Turbo loaded:", Turbo);
  console.log("JavaScript loaded!");
}

// Отладка Turbo
document.addEventListener("turbo:load", () => {
  console.log("Turbo page loaded");
});
document.addEventListener("turbo:submit-start", (event) => {
  console.log("Turbo submit started:", event.detail.formSubmission);
});

