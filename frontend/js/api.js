const API = (() => {
  const baseUrl = localStorage.getItem("apiUrl") || "http://localhost:3000";
  let exchangeRate = Number(localStorage.getItem("exchangeRate")) || 36.5;

  async function request(path, options = {}) {
    const token = localStorage.getItem("token");
    const headers = { ...(options.headers || {}) };
    if (!(options.body instanceof FormData)) headers["Content-Type"] = "application/json";
    if (token) headers.Authorization = `Bearer ${token}`;

    const response = await fetch(`${baseUrl}${path}`, { ...options, headers });
    const data = await response.json().catch(() => ({}));
    if (!response.ok) throw new Error(data.message || "No se pudo completar la solicitud");
    return data;
  }

  function setRate(rate) {
    exchangeRate = Number(rate) || exchangeRate;
    localStorage.setItem("exchangeRate", exchangeRate);
  }

  function toBolivares(amount) {
    return `Bs. ${(Number(amount) * exchangeRate).toLocaleString("es-VE", { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
  }

  return {
    get: (path) => request(path),
    post: (path, body) => request(path, { method: "POST", body: body instanceof FormData ? body : JSON.stringify(body) }),
    put: (path, body) => request(path, { method: "PUT", body: body instanceof FormData ? body : JSON.stringify(body) }),
    del: (path) => request(path, { method: "DELETE" }),
    setRate,
    getRate: () => exchangeRate,
    toBolivares
  };
})();
