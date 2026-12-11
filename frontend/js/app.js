const TASA_BCV_FALLBACK = 36.5;
let tasaBcv = TASA_BCV_FALLBACK;

function showToast(message) {
  let toast = document.querySelector(".toast");
  if (!toast) {
    toast = document.createElement("div");
    toast.className = "toast";
    document.body.appendChild(toast);
  }
  toast.textContent = message;
  toast.classList.add("show");
  clearTimeout(showToast.timer);
  showToast.timer = setTimeout(() => toast.classList.remove("show"), 2600);
}

function getCart() {
  return JSON.parse(localStorage.getItem("cart") || "[]");
}

function saveCart(cart) {
  localStorage.setItem("cart", JSON.stringify(cart));
  updateCartCount();
}

function updateCartCount() {
  const count = getCart().reduce((sum, item) => sum + item.quantity, 0);
  document.querySelectorAll("[data-cart-count]").forEach((element) => {
    element.textContent = count;
  });
}

document.addEventListener("DOMContentLoaded", updateCartCount);

function monedaBolivares(usd) {
  return `Bs ${(Number(usd) * tasaBcv).toLocaleString("es-VE", {
    minimumFractionDigits: 2,
    maximumFractionDigits: 2
  })}`;
}

async function cargarTasaBcv() {
  try {
    const tasa = await API.get("/api/tasa/bcv");
    tasaBcv = Number(tasa.tasa);
    const indicador = document.querySelector("#tasa-bcv");
    if (indicador) indicador.textContent = `1 USD = ${tasaBcv.toLocaleString("es-VE", { minimumFractionDigits: 2, maximumFractionDigits: 2 })} Bs`;
  } catch (_error) {
    const indicador = document.querySelector("#tasa-bcv");
    if (indicador) indicador.textContent = "Tasa temporal no disponible";
  }
}

function iniciarCatalogo() {
  const contenedor = document.querySelector("#catalogo-grid");
  if (!contenedor || typeof CATALOGO_VESTIDOS === "undefined") return;

  const buscador = document.querySelector("#busqueda");
  const orden = document.querySelector("#orden-precio");
  const disponibilidad = document.querySelector("#disponibilidad");
  const filtrosColor = document.querySelector("#filtros-color");
  let colorSeleccionado = "";
  let modoMoneda = "ambos";
  const monedaActiva = new Map();

  CATALOGO_VESTIDOS.forEach((prenda) => monedaActiva.set(prenda.id_prenda, prenda.colores[0]?.id_color || ""));

  const colores = new Map();
  CATALOGO_VESTIDOS.forEach((prenda) => {
    prenda.colores.forEach((color) => {
      if (!colores.has(color.id_color)) colores.set(color.id_color, color);
    });
  });

  filtrosColor.innerHTML = "";
  const todos = document.createElement("button");
  todos.type = "button";
  todos.className = "filtro-color activo";
  todos.dataset.color = "";
  todos.innerHTML = '<span class="todos-circulo"></span><span>Todos los colores</span>';
  filtrosColor.appendChild(todos);

  colores.forEach((color) => {
    const boton = document.createElement("button");
    boton.type = "button";
    boton.className = "filtro-color";
    boton.dataset.color = color.id_color;
    boton.innerHTML = `<span class="swatch" style="background:${color.codigo_hex}"></span><span>${color.nombre}</span>`;
    filtrosColor.appendChild(boton);
  });

  function tarjeta(prenda) {
    const idColor = monedaActiva.get(prenda.id_prenda) || prenda.colores[0]?.id_color;
    const color = prenda.colores.find((item) => item.id_color === idColor) || prenda.colores[0];
    const disponible = color && color.stock_disponible > 0;

    const precios = modoMoneda === "usd"
      ? `<strong>$ ${prenda.precio_unitario_usd.toFixed(2)} USD</strong><small>$ ${prenda.precio_mayor_usd.toFixed(2)} USD al mayor</small>`
      : modoMoneda === "bs"
        ? `<strong>${monedaBolivares(prenda.precio_unitario_usd)}</strong><small>${monedaBolivares(prenda.precio_mayor_usd)} al mayor</small>`
        : `<strong>$ ${prenda.precio_unitario_usd.toFixed(2)} USD</strong><small>${monedaBolivares(prenda.precio_unitario_usd)} · al mayor $ ${prenda.precio_mayor_usd.toFixed(2)} USD</small>`;

    const swatches = prenda.colores.map((item) => `
      <button type="button"
        class="swatch-tarjeta ${item.id_color === color.id_color ? "activo" : ""}"
        style="background:${item.codigo_hex}"
        data-prenda="${prenda.id_prenda}"
        data-color="${item.id_color}"
        title="${item.nombre}"
        aria-label="Seleccionar ${item.nombre}">
      </button>
    `).join("");

    return `
      <article class="card producto-card" data-prenda="${prenda.id_prenda}" data-colores="${prenda.colores.map((item) => item.id_color).join(" ")}">
        <div class="catalogo-ficha ${disponible ? "" : "bajo-confeccion"}">
          <strong>${prenda.nombre.replace("Vestido ", "Vestido<br>")}</strong>
          <div class="silhouette" ${color ? `style="background:linear-gradient(135deg,${color.codigo_hex},#3B1A2A)"` : ""}></div>
          <span class="codigo-sku">${prenda.codigo_sku}</span>
        </div>
        <div class="card-body">
          <span class="etiqueta-talla">Talla Única</span>
          <h3>${prenda.nombre}</h3>
          <p class="descripcion-producto">${prenda.descripcion}</p>
          <div class="fila-colores">${swatches}</div>
          <div class="estado-color" data-estado="${prenda.id_prenda}">
            <strong>${color.nombre}</strong>
            <span class="${disponible ? "disponible" : "agotado"}">${disponible ? `Disponible · ${color.stock_disponible} en stock` : "Agotado / Bajo confección"}</span>
          </div>
          <div class="price">
            <div>${precios}<small>A partir de ${prenda.minimo_mayor_n} piezas del mismo modelo</small></div>
          </div>
          <button class="button rose boton-agregar" type="button" data-agregar="${prenda.id_prenda}">
            ${disponible ? "Agregar al carrito" : "Solicitar confección"}
          </button>
        </div>
      </article>
    `;
  }

  function renderizar() {
    let prendas = CATALOGO_VESTIDOS.filter((prenda) => {
      if (!colorSeleccionado) return true;
      return prenda.colores.some((color) => color.id_color === colorSeleccionado);
    });

    const texto = (buscador.value || "").trim().toLowerCase();
    if (texto) {
      prendas = prendas.filter((prenda) =>
        `${prenda.nombre} ${prenda.codigo_sku} ${prenda.descripcion}`
          .toLowerCase().includes(texto)
      );
    }

    if (disponibilidad.value === "disponibles") {
      prendas = prendas.filter((prenda) => {
        const id = monedaActiva.get(prenda.id_prenda);
        const color = prenda.colores.find((item) => item.id_color === id) || prenda.colores[0];
        return color.stock_disponible > 0;
      });
    }

    if (orden.value === "menor") prendas = [...prendas].sort((a, b) => a.precio_unitario_usd - b.precio_unitario_usd);
    if (orden.value === "mayor") prendas = [...prendas].sort((a, b) => b.precio_unitario_usd - a.precio_unitario_usd);

    contenedor.innerHTML = prendas.length
      ? prendas.map(tarjeta).join("")
      : '<p class="sin-resultados">No se encontraron vestidos con estos filtros.</p>';
  }

  filtrosColor.addEventListener("click", (event) => {
    const boton = event.target.closest("[data-color]");
    if (!boton) return;
    colorSeleccionado = boton.dataset.color;
    filtrosColor.querySelectorAll(".filtro-color").forEach((item) => item.classList.remove("activo"));
    boton.classList.add("activo");
    renderizar();
  });

  contenedor.addEventListener("click", (event) => {
    const swatch = event.target.closest(".swatch-tarjeta");
    if (swatch) {
      monedaActiva.set(swatch.dataset.prenda, swatch.dataset.color);
      renderizar();
      return;
    }

    const agregar = event.target.closest("[data-agregar]");
    if (!agregar) return;
    const prenda = CATALOGO_VESTIDOS.find((item) => item.id_prenda === agregar.dataset.agregar);
    const idColor = monedaActiva.get(prenda.id_prenda);
    const color = prenda.colores.find((item) => item.id_color === idColor) || prenda.colores[0];
    const cart = getCart();
    const clave = `${prenda.id_prenda}-${color.id_color}`;
    const item = cart.find((entry) => entry.clave === clave);
    if (item) item.quantity += 1;
    else cart.push({
      clave,
      id_prenda: prenda.id_prenda,
      codigo_sku: prenda.codigo_sku,
      name: prenda.nombre,
      color: color.nombre,
      id_color: color.id_color,
      quantity: 1,
      precioUnitarioUsd: prenda.precio_unitario_usd,
      precioMayorUsd: prenda.precio_mayor_usd,
      minimoMayor: prenda.minimo_mayor_n
    });
    saveCart(cart);
    showToast(color.stock_disponible > 0
      ? `${prenda.nombre} · ${color.nombre} agregado al carrito`
      : `Solicitud de confección registrada para ${prenda.nombre} · ${color.nombre}`);
  });

  buscador.addEventListener("input", renderizar);
  orden.addEventListener("change", renderizar);
  disponibilidad.addEventListener("change", renderizar);

  const toggle = document.querySelector("#toggle-moneda");
  toggle.addEventListener("click", () => {
    if (modoMoneda === "ambos") modoMoneda = "usd";
    else if (modoMoneda === "usd") modoMoneda = "bs";
    else modoMoneda = "ambos";
    toggle.dataset.moneda = modoMoneda;
    toggle.textContent = modoMoneda === "ambos" ? "Ver en USD" : modoMoneda === "usd" ? "Ver en Bs" : "Ver ambos";
    renderizar();
  });

  renderizar();
}

document.addEventListener("DOMContentLoaded", iniciarCatalogo);
document.addEventListener("DOMContentLoaded", cargarTasaBcv);
