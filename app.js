const form = document.querySelector("#request-form");
const supabaseClient = window.supabase.createClient(
  window.SUPABASE_URL,
  window.SUPABASE_PUBLISHABLE_KEY
);

form?.addEventListener("submit", async (event) => {
  event.preventDefault();

  const status = document.querySelector("#form-status");
  const button = form.querySelector('button[type="submit"]');
  const data = Object.fromEntries(new FormData(form));

  button.disabled = true;
  status.textContent = "Transmission en cours…";
  status.className = "status";

  try {
    const { error } = await supabaseClient.from("requests").insert({
      type: data.type,
      contact: data.contact.trim(),
      subject: data.subject.trim(),
      message: data.message.trim()
    });

    if (error) throw error;

    form.reset();
    status.textContent = "Demande envoyée. Merci pour ta contribution !";
    status.className = "status success";
  } catch (error) {
    console.error(error);
    status.textContent = "Envoi impossible. Vérifie la configuration Supabase et réessaie.";
    status.className = "status error";
  } finally {
    button.disabled = false;
  }
});