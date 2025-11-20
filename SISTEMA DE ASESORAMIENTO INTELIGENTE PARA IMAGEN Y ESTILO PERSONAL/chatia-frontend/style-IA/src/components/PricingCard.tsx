import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Check } from "lucide-react";
import { useNavigate } from "react-router-dom";
import { useState, useEffect } from "react";
import PayPalButton from "./PayPalButton";
import { getCurrentUser } from "@/integrations/supabase/apiClient"; // 👈 asegúrate de que apunta al apiClient correcto

interface PricingCardProps {
  title: string;
  price: string;
  description: string;
  features: string[];
  popular?: boolean;
  planId: string;
}

const PricingCard = ({ title, price, description, features, popular = false, planId }: PricingCardProps) => {
  const navigate = useNavigate();
  interface User {
    id: string;
    email: string;
    // Add other properties as needed based on getCurrentUser's return value
  }

  const [user, setUser] = useState<User | null>(null);
  const [showPayPal, setShowPayPal] = useState(false);

  // ✅ Obtener usuario actual
  useEffect(() => {
    getCurrentUser()
      .then((data) => setUser(data))
      .catch(() => setUser(null));
  }, []);

  const handleSelectPlan = () => {
    if (!user) {
      navigate("/auth");
    } else {
      setShowPayPal(true);
    }
  };

  return (
    <Card
      className={`relative flex flex-col h-full transition-all duration-300 hover:scale-105 ${
        popular
          ? "border-primary shadow-[0_0_30px_rgba(168,85,247,0.4)]"
          : "hover:shadow-elegant"
      }`}
    >
      {popular && (
        <div className="absolute -top-4 left-1/2 transform -translate-x-1/2">
          <span className="bg-gradient-to-r from-primary to-accent text-primary-foreground px-4 py-1 rounded-full text-sm font-semibold">
            Más Popular
          </span>
        </div>
      )}

      <CardHeader className="text-center pb-8 pt-8">
        <CardTitle className="text-2xl mb-2">{title}</CardTitle>
        <CardDescription className="text-base">{description}</CardDescription>
        <div className="mt-4">
          <span className="text-5xl font-bold bg-gradient-to-r from-primary to-accent bg-clip-text text-transparent">
            {price}
          </span>
          <span className="text-muted-foreground ml-2">/mes</span>
        </div>
      </CardHeader>

      <CardContent className="flex-grow">
        <ul className="space-y-3">
          {features.map((feature, index) => (
            <li key={index} className="flex items-start gap-3">
              <Check className="h-5 w-5 text-primary flex-shrink-0 mt-0.5" />
              <span className="text-sm">{feature}</span>
            </li>
          ))}
        </ul>
      </CardContent>

      <CardFooter className="flex-col gap-2">
        {!showPayPal ? (
          <Button
            className="w-full"
            variant={popular ? "default" : "outline"}
            size="lg"
            onClick={handleSelectPlan}
          >
            {user ? "Suscribirse" : "Iniciar Sesión para Suscribirse"}
          </Button>
        ) : (
          <>
            <PayPalButton
              planId={planId}
              amount={price.replace("$", "")}
              planName={title}
            />
            <Button
              variant="ghost"
              size="sm"
              onClick={() => setShowPayPal(false)}
              className="w-full"
            >
              Cancelar
            </Button>
          </>
        )}
      </CardFooter>
    </Card>
  );
};

export default PricingCard;
