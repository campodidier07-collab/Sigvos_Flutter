import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../data/usuario_model.dart';
import '../state/usuario_controller.dart';

class UsuariosScreen extends StatefulWidget {
  const UsuariosScreen({super.key});

  @override
  State<UsuariosScreen> createState() => _UsuariosScreenState();
}

class _UsuariosScreenState extends State<UsuariosScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UsuarioController>().fetchUsuarios();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userCtrl = context.watch<UsuarioController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        title: const Text(
          'Equipo & Personal Agrícola',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Recargar',
            onPressed: () => userCtrl.fetchUsuarios(refresh: true),
          ),
          IconButton(
            icon: const Icon(Icons.person_add_alt_1_rounded),
            tooltip: 'Nuevo Miembro',
            onPressed: () => _showUsuarioModal(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // ── Buscador ──────────────────────────────────────────────────────
          Container(
            color: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o correo...',
                hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
                prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted, size: 20),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          userCtrl.setBusqueda('');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
              onSubmitted: (val) => userCtrl.setBusqueda(val),
            ),
          ),

          // ── Filtro por Rol ────────────────────────────────────────────────
          if (userCtrl.roles.isNotEmpty)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildRolFilterChip(null, 'Todos', userCtrl),
                    ...userCtrl.roles.map(
                      (r) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _buildRolFilterChip(r.id, r.nombre, userCtrl),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          // ── Lista de Usuarios ─────────────────────────────────────────────
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => userCtrl.fetchUsuarios(refresh: true),
              color: AppColors.forest,
              child: _buildList(context, userCtrl),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.forest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Nuevo Miembro'),
        onPressed: () => _showUsuarioModal(context),
      ),
    );
  }

  Widget _buildRolFilterChip(int? idRol, String label, UsuarioController ctrl) {
    final isSelected = ctrl.idRolFiltro == idRol;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.forest,
      labelStyle: TextStyle(
        fontSize: 12.5,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? Colors.white : const Color(0xFF475569),
      ),
      backgroundColor: const Color(0xFFF1F5F9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? AppColors.forest : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      showCheckmark: false,
      onSelected: (_) => ctrl.setFiltroRol(idRol),
    );
  }

  Widget _buildList(BuildContext context, UsuarioController ctrl) {
    if (ctrl.isLoading && ctrl.usuarios.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppColors.forest));
    }

    if (ctrl.errorMessage != null && ctrl.usuarios.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline_rounded, size: 56, color: Colors.redAccent),
              const SizedBox(height: 12),
              Text(ctrl.errorMessage!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ctrl.fetchUsuarios(refresh: true),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    if (ctrl.usuarios.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.people_outline_rounded, size: 64, color: AppColors.muted),
              SizedBox(height: 16),
              Text('No se encontraron miembros', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Registra trabajadores o administradores para colaborar en Sigvos.', textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
      itemCount: ctrl.usuarios.length,
      itemBuilder: (context, index) {
        final usuario = ctrl.usuarios[index];
        return _buildUsuarioCard(context, usuario);
      },
    );
  }

  Widget _buildUsuarioCard(BuildContext context, UsuarioEquipoModel usuario) {
    final initial = usuario.nombre.isNotEmpty ? usuario.nombre[0].toUpperCase() : 'U';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(color: Color(0x04000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: usuario.esAdmin ? const Color(0xFFE0E7FF) : const Color(0xFFDCFCE7),
            child: Text(
              initial,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: usuario.esAdmin ? const Color(0xFF4338CA) : const Color(0xFF15803D),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        usuario.nombre,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: usuario.esAdmin ? const Color(0xFFEFF6FF) : const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: usuario.esAdmin ? const Color(0xFFBFDBFE) : const Color(0xFFBBF7D0),
                        ),
                      ),
                      child: Text(
                        usuario.rolNombre ?? (usuario.esAdmin ? 'Administrador' : 'Trabajador'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: usuario.esAdmin ? const Color(0xFF1D4ED8) : const Color(0xFF16A34A),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  usuario.email,
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                if (usuario.telefono != null && usuario.telefono!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF64748B)),
                      const SizedBox(width: 4),
                      Text(usuario.telefono!, style: const TextStyle(fontSize: 11, color: Color(0xFF475569))),
                    ],
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 20, color: Color(0xFF64748B)),
            onSelected: (val) {
              if (val == 'edit') {
                _showUsuarioModal(context, usuario: usuario);
              } else if (val == 'delete') {
                _confirmarEliminacion(context, usuario);
              }
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Editar'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, size: 18, color: Colors.redAccent),
                    SizedBox(width: 8),
                    Text('Eliminar / Desactivar', style: TextStyle(color: Colors.redAccent)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _confirmarEliminacion(BuildContext context, UsuarioEquipoModel usuario) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('¿Eliminar o Desactivar Usuario?'),
        content: Text(
          'Si ${usuario.nombre} tiene actividades asignadas o historial, será desactivado para preservar la trazabilidad.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      final success = await context.read<UsuarioController>().deleteUsuario(usuario.id);
      if (mounted && success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Operación realizada con éxito')),
        );
      }
    }
  }

  void _showUsuarioModal(BuildContext context, {UsuarioEquipoModel? usuario}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _UsuarioFormModal(usuario: usuario),
    );
  }
}

class _UsuarioFormModal extends StatefulWidget {
  const _UsuarioFormModal({this.usuario});

  final UsuarioEquipoModel? usuario;

  @override
  State<_UsuarioFormModal> createState() => _UsuarioFormModalState();
}

class _UsuarioFormModalState extends State<_UsuarioFormModal> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  int _selectedRolId = 2; // Por defecto Trabajador
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.usuario != null) {
      _nombreCtrl.text = widget.usuario!.nombre;
      _emailCtrl.text = widget.usuario!.email;
      _telefonoCtrl.text = widget.usuario!.telefono ?? '';
      _selectedRolId = widget.usuario!.idRol;
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final userCtrl = context.read<UsuarioController>();

    final bool success;
    if (widget.usuario == null) {
      success = await userCtrl.createUsuario(
        nombre: _nombreCtrl.text,
        email: _emailCtrl.text,
        idRol: _selectedRolId,
        password: _passwordCtrl.text,
        telefono: _telefonoCtrl.text.isNotEmpty ? _telefonoCtrl.text : null,
      );
    } else {
      success = await userCtrl.updateUsuario(
        id: widget.usuario!.id,
        nombre: _nombreCtrl.text,
        email: _emailCtrl.text,
        idRol: _selectedRolId,
        telefono: _telefonoCtrl.text.isNotEmpty ? _telefonoCtrl.text : null,
        password: _passwordCtrl.text.isNotEmpty ? _passwordCtrl.text : null,
      );
    }

    setState(() => _submitting = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF16A34A),
            content: Text(
              widget.usuario == null ? '¡Miembro creado con éxito!' : '¡Datos actualizados correctamente!',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.redAccent,
            content: Text(userCtrl.errorMessage ?? 'Error al guardar el usuario'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final userCtrl = context.watch<UsuarioController>();
    final roles = userCtrl.roles;
    final isEditing = widget.usuario != null;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.badge_rounded, color: AppColors.forest, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isEditing ? 'Editar Miembro' : 'Nuevo Miembro de Equipo',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 24),

              // Nombre
              const Text('Nombre Completo *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _nombreCtrl,
                decoration: InputDecoration(
                  hintText: 'Ej. María Pérez',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (val) => val == null || val.trim().isEmpty ? 'Ingrese el nombre' : null,
              ),
              const SizedBox(height: 14),

              // Email
              const Text('Correo Electrónico *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: 'Ej. maria@sigvos.com',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Ingrese el correo';
                  if (!val.contains('@')) return 'Ingrese un correo válido';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              // Rol
              const Text('Rol en la Finca / Sistema *', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              DropdownButtonFormField<int>(
                value: _selectedRolId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                items: roles.isNotEmpty
                    ? roles.map((r) => DropdownMenuItem(value: r.id, child: Text(r.nombre))).toList()
                    : const [
                        DropdownMenuItem(value: 1, child: Text('Administrador')),
                        DropdownMenuItem(value: 2, child: Text('Trabajador')),
                      ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedRolId = val);
                },
              ),
              const SizedBox(height: 14),

              // Teléfono
              const Text('Teléfono de Contacto', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _telefonoCtrl,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  hintText: 'Ej. 3101234567',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 14),

              // Contraseña
              Text(
                isEditing ? 'Nueva Contraseña (Opcional)' : 'Contraseña de Acceso *',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: isEditing ? 'Dejar en blanco para no cambiar' : 'Mínimo 6 caracteres',
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                validator: (val) {
                  if (!isEditing && (val == null || val.length < 6)) {
                    return 'La contraseña debe tener al menos 6 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Botón Guardar
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.forest,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          isEditing ? 'Guardar Cambios' : 'Registrar Miembro',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
