import { useEffect, useState } from "react";
import { useNavigate } from "react-router-dom";
import { Button } from "@/components/ui/button";
import Hero from "@/components/Hero";
import PricingCard from "@/components/PricingCard";
import { getCurrentUser, logoutUser } from "@/integrations/supabase/apiClient";

interface User {
  id: number;
  email: string;
}

const Index = () => {
  const navigate = useNavigate();
  const [user, setUser] = useState<User | null>(null);

  useEffect(() => {
    const fetchUser = async () => {
      try {
        const currentUser = await getCurrentUser();
        setUser(currentUser || null);
      } catch (err) {
        setUser(null);
      }
    };

    fetchUser();
  }, []);

  const handleSignOut = async () => {
    try {
      await logoutUser(); 
      setUser(null);
    } catch (err) {
      console.error("Error al cerrar sesión", err);
    }
  };

  const plans = [
    {
      title: "Básico",
      price: "$29",
      description: "Perfecto para empezar tu transformación",
      planId: "P-BASIC-PLAN-ID",
      features: [
        "Análisis de colorimetría personal",
        "Guía de estilo básica",
        "1 consulta mensual",
        "Acceso a recursos digitales",
        "Soporte por email",
      ],
    },
    {
      title: "Premium",
      price: "$79",
      description: "El más completo para resultados profesionales",
      planId: "P-PREMIUM-PLAN-ID",
      features: [
        "Todo lo incluido en Básico",
        "Análisis de morfología corporal",
        "Personal shopping virtual",
        "4 consultas mensuales",
        "Asesoría de maquillaje y peinado",
        "Soporte prioritario 24/7",
        "Actualizaciones trimestrales",
      ],
      popular: true,
    },
    {
      title: "Elite",
      price: "$149",
      description: "Experiencia VIP con atención personalizada",
      planId: "P-ELITE-PLAN-ID",
      features: [
        "Todo lo incluido en Premium",
        "Consultas ilimitadas",
        "Personal shopping presencial",
        "Asesoría de guardarropa completa",
        "Acompañamiento en eventos",
        "Sesión fotográfica profesional",
        "Acceso exclusivo a eventos de moda",
      ],
    },
  ];

  return (
    <div className="min-h-screen">
      {/* Header */}
      <header className="fixed top-0 left-0 right-0 z-50 backdrop-blur-md bg-background/80 border-b border-border">
        <div className="container mx-auto px-4 py-4 flex justify-between items-center">
          <h2 className="text-2xl font-bold bg-gradient-to-r from-primary to-accent bg-clip-text text-transparent">
            STYLE-IA
          </h2>
          <div>
            {user ? (
              <div className="flex items-center gap-4">
                <span className="text-sm text-muted-foreground">{user.email}</span>
                <Button onClick={handleSignOut} variant="outline">
                  Cerrar Sesión
                </Button>
              </div>
            ) : (
              <Button onClick={() => navigate('/auth')} variant="default">
                Iniciar Sesión
              </Button>
            )}
          </div>
        </div>
      </header>

      <div className="pt-16">
        <Hero />

        {/* Pricing Section */}
        <section id="planes" className="py-20 px-4" style={{ background: 'var(--gradient-subtle)' }}>
          <div className="container mx-auto">
            <div className="text-center mb-16 animate-fade-in">
              <h2 className="text-4xl md:text-5xl font-bold mb-4">
                Elige tu Plan Perfecto
              </h2>
              <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
                Planes diseñados para cada etapa de tu transformación personal
              </p>
            </div>

            <div className="grid md:grid-cols-3 gap-8 max-w-6xl mx-auto">
              {plans.map((plan, index) => (
                <div key={plan.title} className="animate-fade-in" style={{ animationDelay: `${index * 0.1}s` }}>
                  <PricingCard {...plan} />
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* Features Section */}
        <section className="py-20 px-4 bg-background">
          <div className="container mx-auto text-center">
            <h2 className="text-3xl md:text-4xl font-bold mb-12">
              ¿Por qué elegir STYLE-IA?
            </h2>
            <div className="grid md:grid-cols-3 gap-8 max-w-5xl mx-auto">
              <div className="p-6 rounded-lg bg-card border border-border hover:shadow-elegant transition-all duration-300">
                <div className="text-4xl mb-4">✨</div>
                <h3 className="text-xl font-semibold mb-2">Profesionales Expertos</h3>
                <p className="text-muted-foreground">
                  Asesores certificados con años de experiencia en moda y estilo
                </p>
              </div>
              <div className="p-6 rounded-lg bg-card border border-border hover:shadow-elegant transition-all duration-300">
                <div className="text-4xl mb-4">🎯</div>
                <h3 className="text-xl font-semibold mb-2">Totalmente Personalizado</h3>
                <p className="text-muted-foreground">
                  Planes adaptados a tu estilo, presupuesto y objetivos únicos
                </p>
              </div>
              <div className="p-6 rounded-lg bg-card border border-border hover:shadow-elegant transition-all duration-300">
                <div className="text-4xl mb-4">📱</div>
                <h3 className="text-xl font-semibold mb-2">100% Digital</h3>
                <p className="text-muted-foreground">
                  Accede desde cualquier lugar, en cualquier momento
                </p>
              </div>
            </div>
          </div>
        </section>

        {/* Footer */}
        <footer className="py-12 px-4 bg-card border-t border-border">
          <div className="container mx-auto text-center">
            <h3 className="text-2xl font-bold mb-4 bg-gradient-to-r from-primary to-accent bg-clip-text text-transparent">
              STYLE-IA
            </h3>
            <p className="text-muted-foreground">
              © 2025 STYLE-IA. Tu mejor versión te espera.
            </p>
          </div>
        </footer>
      </div>
    </div>
  );
};

export default Index;
