import { useState } from "react";
import { useNavigate } from "react-router-dom";
import { loginUser, signUpUser } from "@/integrations/supabase/apiClient";
import { useToast } from "@/hooks/use-toast";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardDescription, CardFooter, CardHeader, CardTitle } from "@/components/ui/card";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
interface User {
  id: string;
  email: string;
}

const Auth = () => {
  const navigate = useNavigate();
  const { toast } = useToast();

  
  const [loading, setLoading] = useState(false);
  const [user, setUser] = useState<User | null>(null);

  const handleSignIn = async (e: React.FormEvent<HTMLFormElement>) => {
    e.preventDefault();
    setLoading(true);

    const formData = new FormData(e.currentTarget);
    const email = formData.get("email") as string;
    const password = formData.get("password") as string;

    if (!email || !password) {
      toast({ title: "Error", description: "Completa todos los campos", variant: "destructive" });
      setLoading(false);
      return;
    }

    try {
      const user = await loginUser(email, password);
      setUser(user);
      navigate('/');
    } catch (err: unknown) {
      const errorMessage = err instanceof Error ? err.message : "Ocurrió un error desconocido";
      toast({ title: "Error al iniciar sesión", description: errorMessage, variant: "destructive" });
    }

    setLoading(false);
  };

const handleSignUp = async (e: React.FormEvent<HTMLFormElement>) => {
  e.preventDefault();
  setLoading(true);

  const formData = new FormData(e.currentTarget);
  const email = formData.get("email") as string;
  const password = formData.get("password") as string;

  if (!email || !password) {
    toast({
      title: "Error",
      description: "Completa todos los campos",
      variant: "destructive",
    });
    setLoading(false);
    return;
  }

  // Extraer usuario del correo antes del "@"
  const name = email.split("@")[0];

  try {
    // Llamar al backend pasando name
    const newUser = await signUpUser(email, password, name);

    toast({
      title: "Registro exitoso",
      description: `Bienvenido, ${name}`,
    });
    navigate('/');
  } catch (err: unknown) {
    const errorMessage = err instanceof Error ? err.message : String(err);
    toast({
      title: "Error al registrarse",
      description: errorMessage,
      variant: "destructive",
    });
  }

  setLoading(false);
};


   return (
    <div className="min-h-screen flex items-center justify-center p-4" style={{ background: 'var(--gradient-subtle)' }}>
      <Card className="w-full max-w-md shadow-elegant">
        <CardHeader className="text-center">
          <CardTitle className="text-3xl font-bold bg-gradient-to-r from-primary to-accent bg-clip-text text-transparent">
            Style-IA
          </CardTitle>
          <CardDescription>
            Accede a tu asesoramiento personalizado de imagen
          </CardDescription>
        </CardHeader>
        
        <CardContent>
          <Tabs defaultValue="login" className="w-full">
            <TabsList className="grid w-full grid-cols-2 mb-6">
              <TabsTrigger value="login">Iniciar Sesión</TabsTrigger>
              <TabsTrigger value="signup">Registrarse</TabsTrigger>
            </TabsList>
            
            <TabsContent value="login">
              <form onSubmit={handleSignIn} className="space-y-4">
                <div className="space-y-2">
                  <Label htmlFor="login-email">Email</Label>
                  <Input
                    id="login-email"
                    name="email"
                    type="email"
                    placeholder="tu@email.com"
                    required
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="login-password">Contraseña</Label>
                  <Input
                    id="login-password"
                    name="password"
                    type="password"
                    placeholder="••••••••"
                    required
                  />
                </div>
                <Button type="submit" className="w-full" disabled={loading}>
                  {loading ? "Iniciando..." : "Iniciar Sesión"}
                </Button>
              </form>
            </TabsContent>
            
            <TabsContent value="signup">
              <form onSubmit={handleSignUp} className="space-y-4">
                <div className="space-y-2">
                  <Label htmlFor="signup-email">Email</Label>
                  <Input
                    id="signup-email"
                    name="email"
                    type="email"
                    placeholder="tu@email.com"
                    required
                  />
                </div>
                <div className="space-y-2">
                  <Label htmlFor="signup-password">Contraseña</Label>
                  <Input
                    id="signup-password"
                    name="password"
                    type="password"
                    placeholder="••••••••"
                    required
                    minLength={6}
                  />
                </div>
                <Button type="submit" className="w-full" disabled={loading}>
                  {loading ? "Registrando..." : "Crear Cuenta"}
                </Button>
              </form>
            </TabsContent>
          </Tabs>
        </CardContent>
        
        <CardFooter className="flex justify-center">
          <Button variant="link" onClick={() => navigate('/')}>
            Volver al inicio
          </Button>
        </CardFooter>
      </Card>
    </div>
  );
};

export default Auth;