import 'dart:async';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_links/app_links.dart';

import 'constants/app_colors.dart';
import 'models/producto.dart';
import 'models/item_carrito.dart';
import 'services/carrito_service.dart';
import 'services/producto_service.dart';

import 'login_screen.dart';
import 'perfil_screen.dart';
import 'carrito_screen.dart';
import 'restablecer_screen.dart';

void main() {
  runApp(const MercadoClickApp());
}

// Navegador global para abrir pantallas desde enlaces externos.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Formatea los precios con separadores de miles.
String formatearPrecio(double precio) {
  final valor = precio.toStringAsFixed(0);

  final resultado = valor.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (match) => '.',
  );

  return '\$$resultado';
}

class MercadoClickApp extends StatefulWidget {
  const MercadoClickApp({super.key});

  @override
  State<MercadoClickApp> createState() => _MercadoClickAppState();
}

class _MercadoClickAppState extends State<MercadoClickApp> {
  final AppLinks appLinks = AppLinks();

  StreamSubscription<Uri>? suscripcionEnlaces;

  @override
  void initState() {
    super.initState();
    configurarEnlaces();
  }

  // Configura la recepción de enlaces externos.
  Future<void> configurarEnlaces() async {
    // Detecta enlaces cuando la aplicación ya está abierta.
    suscripcionEnlaces = appLinks.uriLinkStream.listen((uri) {
      procesarEnlace(uri);
    });

    // Detecta si la aplicación se abrió desde un enlace.
    final uriInicial = await appLinks.getInitialLink();

    if (!mounted) return;

    if (uriInicial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          procesarEnlace(uriInicial);
        }
      });
    }
  }

  // Extrae el token y abre la pantalla de recuperación.
  void procesarEnlace(Uri uri) {
    if (uri.scheme == 'mercadoclick' && uri.host == 'recuperar') {
      final token = uri.queryParameters['token'];

      if (token != null && token.isNotEmpty) {
        navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (context) => RestablecerScreen(token: token),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    suscripcionEnlaces?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'MercadoClick',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: fondo,
        colorScheme: ColorScheme.fromSeed(seedColor: azul),
        fontFamily: 'Roboto',
      ),
      home: const InicioScreen(),
    );
  }
}

class InicioScreen extends StatefulWidget {
  const InicioScreen({super.key});

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  // Servicios.
  final CarritoService servicioCarrito = CarritoService();
  final ProductoService servicioProductos = ProductoService();

  // Datos del carrito.
  List<ItemCarrito> carrito = [];

  // Datos de los productos.
  List<Producto> productos = [];

  int categoriaSeleccionada = 0;
  int paginaSeleccionada = 0;

  final TextEditingController buscador = TextEditingController();

  bool cargando = true;
  String? error;

  final List<String> categorias = ['Todos', 'Lácteos', 'Snacks', 'Bebidas'];

  @override
  void initState() {
    super.initState();

    cargarProductos();
    recuperarCarrito();
  }

  // Consulta los productos de la API.
  Future<void> cargarProductos() async {
    try {
      final datos = await servicioProductos.obtenerProductos();

      if (!mounted) return;

      setState(() {
        productos = datos
            .map((producto) => Producto.fromJson(producto))
            .toList();

        cargando = false;
        error = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        cargando = false;
        error = e.toString();
      });
    }
  }

  // Recupera el carrito guardado en el dispositivo.
  Future<void> recuperarCarrito() async {
    try {
      final datos = await servicioCarrito.cargarCarrito();

      if (!mounted) return;

      setState(() {
        carrito = datos;
      });
    } catch (e) {
      debugPrint('Error al recuperar el carrito: $e');
    }
  }

  // Agrega un producto o aumenta su cantidad.
  Future<void> agregarAlCarrito(Producto producto) async {
    setState(() {
      final indice = carrito.indexWhere(
        (item) => item.producto.nombre == producto.nombre,
      );

      if (indice != -1) {
        carrito[indice].cantidad++;
      } else {
        carrito.add(ItemCarrito(producto: producto));
      }
    });

    try {
      await servicioCarrito.guardarCarrito(carrito);
    } catch (e) {
      debugPrint('Error al guardar el carrito: $e');
    }
  }

  // Calcula la cantidad total de unidades.
  int get cantidadTotalCarrito {
    return carrito.fold(0, (total, item) => total + item.cantidad);
  }

  // Controla la navegación inferior.
  Future<void> cambiarPagina(int index) async {
    // Inicio.
    if (index == 0) {
      setState(() {
        paginaSeleccionada = 0;
      });
    }
    // Productos.
    else if (index == 1) {
      setState(() {
        paginaSeleccionada = 1;
      });
    }
    // Carrito.
    else if (index == 2) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CarritoScreen(carrito: carrito),
        ),
      );

      await recuperarCarrito();

      if (!mounted) return;

      setState(() {
        paginaSeleccionada = 0;
      });
    }
    // Perfil.
    else if (index == 3) {
      final preferencias = await SharedPreferences.getInstance();

      final token = preferencias.getString('token');

      if (!mounted) return;

      // Si no hay sesión, primero abre el login.
      if (token == null) {
        final resultado = await Navigator.push<bool>(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );

        // Si el login fue exitoso, abre el perfil.
        if (resultado == true && mounted) {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PerfilScreen()),
          );
        }
      } else {
        // Si ya hay sesión, abre directamente el perfil.
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const PerfilScreen()),
        );
      }

      if (!mounted) return;

      setState(() {
        paginaSeleccionada = 0;
      });
    }
  }

  @override
  void dispose() {
    buscador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productosFiltrados = productos.where((producto) {
      final coincideCategoria =
          categoriaSeleccionada == 0 ||
          producto.categoria == categorias[categoriaSeleccionada];

      final textoBusqueda = buscador.text.trim().toLowerCase();

      final coincideBusqueda = producto.nombre.toLowerCase().contains(
        textoBusqueda,
      );

      return coincideCategoria && coincideBusqueda;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            const Icon(Icons.shopping_bag, color: azul, size: 30),
            const SizedBox(width: 8),
            const Text(
              'Mercado',
              style: TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Click',
              style: TextStyle(color: azul, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Buscador.
              TextField(
                controller: buscador,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: '¿Qué estás buscando?',
                  prefixIcon: const Icon(Icons.search, color: azul),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Banner principal.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [azul, azulOscuro]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Las mejores ofertas del día',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Compra fácil, rápido y seguro.',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          categoriaSeleccionada = 0;
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: azulOscuro,
                      ),
                      child: const Text('Ver ofertas'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Categorías.
              const Text(
                'Categorías',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categorias.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    return ChoiceChip(
                      label: Text(categorias[index]),
                      selected: categoriaSeleccionada == index,
                      selectedColor: azul,
                      labelStyle: TextStyle(
                        color: categoriaSeleccionada == index
                            ? Colors.white
                            : Colors.black87,
                      ),
                      onSelected: (_) {
                        setState(() {
                          categoriaSeleccionada = index;
                        });
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Título de productos.
              const Text(
                'Productos destacados',
                style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 14),

              // Cargando, error o productos.
              if (cargando)
                const Padding(
                  padding: EdgeInsets.all(30),
                  child: Center(child: CircularProgressIndicator(color: azul)),
                )
              else if (error != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 40,
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'No pudimos cargar los productos.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              cargando = true;
                              error = null;
                            });

                            cargarProductos();
                          },
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                )
              else if (productosFiltrados.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No se encontraron productos.')),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: productosFiltrados.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemBuilder: (context, index) {
                    final producto = productosFiltrados[index];

                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEAF3FF),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Image.asset(
                                  producto.imagen,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 40,
                                      color: Colors.grey,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          Text(
                            producto.nombre,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            formatearPrecio(producto.precio),
                            style: const TextStyle(
                              color: azulOscuro,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),

                          const SizedBox(height: 8),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                await agregarAlCarrito(producto);

                                if (!context.mounted) return;

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${producto.nombre} agregado al carrito',
                                    ),
                                    duration: const Duration(seconds: 1),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: azul,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('Agregar'),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // Navegación inferior.
      bottomNavigationBar: NavigationBar(
        selectedIndex: paginaSeleccionada,
        onDestinationSelected: cambiarPagina,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          const NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: 'Productos',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: cantidadTotalCarrito > 0,
              label: Text('$cantidadTotalCarrito'),
              backgroundColor: azul,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: cantidadTotalCarrito > 0,
              label: Text('$cantidadTotalCarrito'),
              backgroundColor: azul,
              child: const Icon(Icons.shopping_cart),
            ),
            label: 'Carrito',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}
