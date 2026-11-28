const copyButton = document.querySelector(".copy-button");
const commands = document.querySelector("#install-commands");
const status = document.querySelector(".copy-status");

if (navigator.clipboard?.writeText) {
  copyButton.hidden = false;
  copyButton.addEventListener("click", async () => {
    try {
      await navigator.clipboard.writeText(commands.textContent);
      status.textContent = "Commands copied.";
    } catch {
      status.textContent = "Select the commands to copy them manually.";
    }
  });
}
