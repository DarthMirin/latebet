console.log("Hello from Webpack on latebet1.vps.webdock.cloud!");
// app/javascript/application.js
console.log("JavaScript loaded!");

// Ожидаем загрузки DOM
document.addEventListener("DOMContentLoaded", () => {
  const output = document.getElementById("output");

  // 1. Одиночный клик
  const clickButton = document.getElementById("clickButton");
  clickButton.addEventListener("click", () => {
    output.textContent = "You clicked the button!";
    output.style.color = "blue";
  });

  // 2. Двойной клик
  const doubleClickButton = document.getElementById("doubleClickButton");
  doubleClickButton.addEventListener("dblclick", () => {
    output.textContent = "You double-clicked the button!";
    output.style.color = "green";
  });

  // 3. Удержание (долгое нажатие)
  const holdButton = document.getElementById("holdButton");
  let holdTimer;

  holdButton.addEventListener("mousedown", () => {
    holdTimer = setTimeout(() => {
      output.textContent = "You held the button for 1 second!";
      output.style.color = "red";
    }, 1000); // 1 секунда удержания
  });

  holdButton.addEventListener("mouseup", () => {
    clearTimeout(holdTimer);
  });

  holdButton.addEventListener("mouseleave", () => {
    clearTimeout(holdTimer); // Сбрасываем, если мышь ушла с кнопки
  });
});
