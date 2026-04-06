<div align="center">
  <img src="screenshots/logo.png" alt="Logo Juju Docinhus App" width="150"/>
  <h1>🧁  Juju Docinhus</h1>
  <p>O aplicativo nativo do nosso ecossistema de autoatendimento gastronômico.</p>

  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <a href="https://github.com/thiagosiena/juju-docinhus-web"><img src="https://img.shields.io/badge/API--REST-FastAPI-009688?style=for-the-badge&logo=fastapi&logoColor=white" /></a>
  <img src="https://img.shields.io/badge/Auth-Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" />
</div>

<br>

## 📋 Sobre o Projeto

Este repositório contém a interface mobile do **Juju Docinhus**, projetada para oferecer a melhor experiência de usuário na palma da mão. Ele substitui os pedidos manuais via WhatsApp e Instagram, permitindo que o cliente navegue pelo catálogo, adicione itens ao carrinho e envie seu pedido diretamente para a cozinha de forma ágil e intuitiva.

> **💻 Conheça o Ecossistema Completo!**
> Este aplicativo consome uma API robusta em Python (FastAPI), que também alimenta a nossa Plataforma Web e o Painel Administrativo. 
> 👉 [Acesse o repositório do Sistema Web aqui](https://github.com/thiagosiena/juju-docinhus-web)

---

## 🚀 Arquitetura e Funcionalidades

O aplicativo foi desenvolvido com foco em performance e usabilidade, seguindo as diretrizes do Material Design:

### 🛒 Recursos do App
- **Autenticação Segura:** Telas de Login, Cadastro e "Esqueceu a senha", integradas nativamente com o **Firebase Auth**.
- **Catálogo Dinâmico:** Consumo da API REST para exibição de categorias e produtos atualizados em tempo real, com tratamento nativo de cache e imagens em Base64.
- **Carrinho Inteligente:** Gerenciamento de estado otimizado para adição, remoção e alteração de quantidade de itens, com recálculo automático de subtotais.
- **Checkout Integrado:** Envio do pedido formatado (com dados do cliente e número da mesa) diretamente para a fila de produção do Painel Administrativo.
- **Transparência:** Tela "Sobre" contendo o detalhamento acadêmico do projeto e os desenvolvedores envolvidos.

---

## 📸 Telas do Aplicativo

<table align="center">
  <tr>
    <td align="center">
      <img src="screenshots/loginscreen.png" width="100%" />
      <br><b>Autenticação Segura</b>
    </td>
    <td align="center">
      <img src="screenshots/homescreen.png" width="100%" />
      <br><b>Catálogo / Cardápio</b>
    </td>
  </tr>
  <tr>
    <td align="center">
      <img src="screenshots/cartscreen.png" width="100%" />
      <br><b>Carrinho de Compras</b>
    </td>
    <td align="center">
      <img src="screenshots/aboutscreen.png" width="100%" />
      <br><b>Sobre o App</b>
    </td>
  </tr>
</table>

---

## 🛠️ Stack Tecnológica

**Desenvolvimento Mobile**
* `Flutter` (SDK) para construção de interfaces multiplataforma reativas.
* `Dart` como linguagem principal de programação.
* `Provider` para injeção de dependências e gerenciamento de estado global.
* `http` (Package) para consumo dos serviços e endpoints da API RESTful.
* `Firebase Authentication` para gestão de identidade e segurança de acesso.

---

## 🎓 Contexto Acadêmico

Este aplicativo mobile faz parte de um ecossistema projetado e desenvolvido de ponta a ponta (Full-Stack) como requisito de avaliação prática para o curso de **Engenharia da Computação** da **Universidade de Ribeirão Preto (UNAERP)**.

* **Disciplina:** Prática Extensionista VIII
* **Desenvolvedores Full-Stack:** * Thiago Salata Siena
  * Pedro Borges Casaroti
* **Professor Orientador:** Rodrigo de Oliveira Plotze

<br>

<div align="center">
  <sub>Desenvolvido com 💖 em Flutter e muita cafeína.</sub>
</div>
