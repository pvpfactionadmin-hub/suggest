const $ = (selector) => document.querySelector(selector);
const supabaseClient = window.supabase.createClient(
  window.SUPABASE_URL,
  window.SUPABASE_PUBLISHABLE_KEY
);

const statusLabels = {
  pending: "Nouvelle",
  in_progress: "En cours",
  resolved: "Résolue",
  rejected: "Refusée"
};
const typeLabels = {
  suggestion: "Suggestion",
  bug: "Bug",
  report: "Report joueur"
};

$("#login").addEventListener("click", login);
$("#admin-password").addEventListener("keydown", (event) => {
  if (event.key === "Enter") login();
});
$("#logout").addEventListener("click", logout);
$("#refresh").addEventListener("click", loadRequests);
$("#filter").addEventListener("change", loadRequests);

async function login() {
  const button = $("#login");
  const password = $("#admin-password").value;
  $("#login-status").textContent = "Vérification…";
  button.disabled = true;

  try {
    const { error } = await supabaseClient.auth.signInWithPassword({
      email: window.STAFF_EMAIL,
      password
    });
    if (error) throw error;

    $("#login-area").hidden = true;
    $("#dashboard").hidden = false;
    $("#admin-password").value = "";
    await loadRequests();
  } catch (error) {
    $("#login-status").textContent = "Mot de passe incorrect ou connexion impossible.";
  } finally {
    button.disabled = false;
  }
}

async function logout() {
  await supabaseClient.auth.signOut();
  $("#dashboard").hidden = true;
  $("#login-area").hidden = false;
  $("#admin-password").value = "";
}

async function loadRequests() {
  const host = $("#requests");
  host.innerHTML = '<p class="empty">Chargement des demandes…</p>';

  try {
    const { data, error } = await supabaseClient
      .from("requests")
      .select("*")
      .order("created_at", { ascending: false });

    if (error) throw error;

    const filter = $("#filter").value;
    const rows = filter === "all" ? data : data.filter((item) => item.status === filter);
    host.innerHTML = "";

    if (!rows.length) {
      host.innerHTML = '<p class="empty">Aucune demande dans cette catégorie.</p>';
      return;
    }

    for (const item of rows) {
      const article = document.createElement("article");
      article.className = "request";
      article.innerHTML = `
        <div class="request-top">
          <span class="role"></span>
          <span class="pill"></span>
        </div>
        <h3></h3>
        <p class="meta"></p>
        <p class="message"></p>
        <label>Statut
          <select class="state">
            <option value="pending">Nouvelle</option>
            <option value="in_progress">En cours</option>
            <option value="resolved">Résolue</option>
            <option value="rejected">Refusée</option>
          </select>
        </label>
        <label>Réponse du staff
          <textarea class="reply" rows="3" maxlength="5000" placeholder="Écris une réponse…"></textarea>
        </label>
        <button class="button save" type="button">Enregistrer les modifications →</button>
        <p class="inline-status" role="status"></p>
      `;

      article.querySelector(".role").textContent = typeLabels[item.type] || item.type;
      article.querySelector(".pill").textContent = statusLabels[item.status] || item.status;
      article.querySelector("h3").textContent = item.subject;
      article.querySelector(".meta").textContent =
        `Contact : ${item.contact || "Non renseigné"} · ${new Date(item.created_at).toLocaleString("fr-FR")}`;
      article.querySelector(".message").textContent = item.message;
      article.querySelector(".state").value = item.status;
      article.querySelector(".reply").value = item.reply || "";

      article.querySelector(".save").addEventListener("click", async () => {
        const saveButton = article.querySelector(".save");
        const message = article.querySelector(".inline-status");
        saveButton.disabled = true;
        message.textContent = "Enregistrement…";

        try {
          const { error } = await supabaseClient
            .from("requests")
            .update({
              status: article.querySelector(".state").value,
              reply: article.querySelector(".reply").value,
              updated_at: new Date().toISOString()
            })
            .eq("id", item.id);

          if (error) throw error;
          message.textContent = "Modifications enregistrées.";
          await loadRequests();
        } catch (error) {
          message.textContent = "Impossible d'enregistrer. Vérifie les permissions Supabase.";
        } finally {
          saveButton.disabled = false;
        }
      });

      host.append(article);
    }
  } catch (error) {
    host.innerHTML = '<p class="empty">Impossible de charger les demandes. Vérifie la connexion et les règles RLS.</p>';
  }
}

// Restaure la session si le staff recharge la page.
(async () => {
  const { data } = await supabaseClient.auth.getSession();
  if (data.session) {
    $("#login-area").hidden = true;
    $("#dashboard").hidden = false;
    await loadRequests();
  }
})();