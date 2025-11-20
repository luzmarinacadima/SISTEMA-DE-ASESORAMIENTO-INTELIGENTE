
const API_URL = import.meta.env.VITE_API_URL || "http://localhost:3000";

async function apiRequest(endpoint: string, options: RequestInit = {}) {
  const res = await fetch(`${API_URL}${endpoint}`, {
    headers: { "Content-Type": "application/json" },
    credentials: "include", 
    ...options,
  });

  if (!res.ok) {
    const errorData = await res.json().catch(() => ({}));
    throw new Error(errorData.message || "Error en la API");
  }

  return res.json();
}

// Auth
export async function signUpUser(email: string, password: string, name: string) {
  return apiRequest("/users", {
    method: "POST",
    body: JSON.stringify({ email, password, name }),
  });
}


export async function loginUser(email: string, password: string) {
  return apiRequest("/users/login", {
    method: "POST",
    body: JSON.stringify({ email, password }),
  });
}

export async function getCurrentUser() {
  return apiRequest("/users");
}

export async function logoutUser() {
  return apiRequest("/users/logout", { method: "POST" });
}
