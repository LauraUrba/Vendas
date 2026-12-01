// Entry point for the build script in your package.json
import "@hotwired/turbo-rails"
import "./controllers"

import { iniciarGaleria } from "./galeria";

iniciarGaleria();

const mensagem: string = "TypeScript funcionando";
console.log(mensagem);

document.addEventListener("click", (evento) => {
    const alvo = evento.target as HTMLElement;
    if (alvo.closest("[data-imprimir]")) {
        window.print();
    }
});

document.addEventListener("beforeinput", (evento) => {
    const campo = evento.target;
    if (
        !(campo instanceof HTMLInputElement) ||
        !campo.matches("[data-validar-quantidade]") ||
        !(evento instanceof InputEvent) ||
        evento.data === null
    ) {
        return;
    }

    if (/[^0-9]/.test(evento.data)) {
        evento.preventDefault();
    }
});

document.addEventListener("input", (evento) => {
    const campo = evento.target;
    if (!(campo instanceof HTMLInputElement) || !campo.matches("[data-validar-quantidade]")) {
        return;
    }

    const mensagem = document.getElementById(campo.dataset.mensagemErro ?? "");
    const textoOriginal = campo.value;
    const inicioSelecao = campo.selectionStart ?? textoOriginal.length;
    const valor = textoOriginal.replace(/[^0-9]/g, "");

    if (valor !== textoOriginal) {
        const novoInicioSelecao = textoOriginal.slice(0, inicioSelecao).replace(/[^0-9]/g, "").length;
        campo.value = valor;
        campo.setSelectionRange(novoInicioSelecao, novoInicioSelecao);
    }

    const erro =
        valor !== "" && Number(valor) < Number(campo.dataset.quantidadeMinima)
          ? "A quantidade precisa ser maior que zero."
          : "";

    campo.setCustomValidity(erro);
    if (erro) {
        campo.setAttribute("aria-invalid", "true");
    } else {
        campo.removeAttribute("aria-invalid");
    }
    if (mensagem) {
        mensagem.textContent = erro;
    }
});