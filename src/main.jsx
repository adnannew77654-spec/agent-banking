import React from "react";
import ReactDOM from "react-dom/client";
import { BrowserRouter } from "react-router-dom";
import App from "./App.jsx";
import "./styles.css";

// Vite uses a relative asset base for Capacitor builds. React Router requires
// an absolute basename, so use "/" inside Android and the Pages path on web.
const viteBase = import.meta.env.BASE_URL;
const routerBase = viteBase.startsWith("/") ? viteBase : "/";
ReactDOM.createRoot(document.getElementById("root")).render(
  <React.StrictMode>
    <BrowserRouter basename={routerBase}>
      <App />
    </BrowserRouter>
  </React.StrictMode>
);
