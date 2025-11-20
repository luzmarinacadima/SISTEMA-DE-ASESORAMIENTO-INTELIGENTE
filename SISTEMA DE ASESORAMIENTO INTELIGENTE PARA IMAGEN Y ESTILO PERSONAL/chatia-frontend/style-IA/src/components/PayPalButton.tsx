import { useEffect, useRef } from "react";
import { useToast } from "@/hooks/use-toast";

interface PayPalButtonProps {
  planId: string;
  amount: string;
  planName: string;
}

declare global {
  interface Window {
    paypal?: any;
  }
}

const PayPalButton = ({ planId, amount, planName }: PayPalButtonProps) => {
  const paypalRef = useRef<HTMLDivElement>(null);
  const { toast } = useToast();

  useEffect(() => {
    const loadPayPalScript = () => {
      if (window.paypal) {
        renderPayPalButton();
        return;
      }

      const script = document.createElement("script");
      const clientId = import.meta.env.VITE_PAYPAL_CLIENT_ID;
      script.src = `https://www.paypal.com/sdk/js?client-id=${clientId}&vault=true&intent=subscription`;
      script.addEventListener("load", renderPayPalButton);
      document.body.appendChild(script);
    };

    const renderPayPalButton = () => {
      if (!window.paypal || !paypalRef.current) return;

      // Clear any existing buttons
      paypalRef.current.innerHTML = "";

      window.paypal
        .Buttons({
          style: {
            shape: "rect",
            color: "gold",
            layout: "vertical",
            label: "subscribe",
          },
          createSubscription: (data: any, actions: any) => {
            // For demo purposes, we'll create a simple subscription
            // In production, you should create subscription plans in PayPal dashboard
            return actions.subscription.create({
              plan_id: planId, // This should be a real PayPal plan ID from your dashboard
              application_context: {
                brand_name: "StyleConsult",
                shipping_preference: "NO_SHIPPING",
              },
            });
          },
          onApprove: async (data: any, actions: any) => {
            console.log("Subscription approved:", data);
            
            toast({
              title: "¡Suscripción Exitosa!",
              description: `Te has suscrito al plan ${planName}. ID: ${data.subscriptionID}`,
            });

            // Here you would typically:
            // 1. Store subscription details in your database
            // 2. Update user's subscription status
            // 3. Send confirmation email
          },
          onError: (err: any) => {
            console.error("PayPal error:", err);
            toast({
              title: "Error en el Pago",
              description: "Hubo un problema al procesar tu suscripción. Intenta de nuevo.",
              variant: "destructive",
            });
          },
          onCancel: () => {
            toast({
              title: "Pago Cancelado",
              description: "Has cancelado el proceso de suscripción.",
            });
          },
        })
        .render(paypalRef.current);
    };

    loadPayPalScript();
  }, [planId, amount, planName, toast]);

  return <div ref={paypalRef} className="mt-4" />;
};

export default PayPalButton;
