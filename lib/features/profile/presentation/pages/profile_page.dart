import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../login/domain/repositories/auth_repository.dart';
import '../../domain/entities/form_schema.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/profile_section_card.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  void _handleSubmit() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    context.read<ProfileBloc>().add(const ProfileSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final authRepository = RepositoryProvider.of<AuthRepository>(context);

    Future<void> logout() async {
      await authRepository.logout();
      if (context.mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Candidate Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'View History',
            onPressed: () {
              Navigator.of(context).pushNamed(AppRoutes.history);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: logout,
          ),
        ],
      ),
      body: SafeArea(
        child: BlocConsumer<ProfileBloc, ProfileState>(
          listener: (context, state) {
            if (state.status == ProfileStatus.failure &&
                state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            } else if (state.status == ProfileStatus.submitSuccess) {
              showDialog<void>(
                context: context,
                builder: (dialogContext) {
                  return AlertDialog(
                    title: const Text('Profile submitted'),
                    content: const Text(
                      'Your profile has been submitted successfully.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: const Text('OK'),
                      ),
                    ],
                  );
                },
              );
            }
          },
          builder: (context, state) {
            if (state.status == ProfileStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == ProfileStatus.failure && state.schema == null) {
              return _ErrorState(
                  onRetry: () =>
                      context.read<ProfileBloc>().add(const ProfileStarted()));
            }
            if (state.schema == null) {
              return const SizedBox.shrink();
            }

            return Form(
              key: _formKey,
              child: _ProfileFormBody(
                schema: state.schema!,
                state: state,
                onSubmit: _handleSubmit,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileFormBody extends StatefulWidget {
  const _ProfileFormBody({
    required this.schema,
    required this.state,
    required this.onSubmit,
  });

  final FormSchema schema;
  final ProfileState state;
  final VoidCallback onSubmit;

  @override
  State<_ProfileFormBody> createState() => _ProfileFormBodyState();
}

class _ProfileFormBodyState extends State<_ProfileFormBody> {
  final Map<String, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  @override
  void didUpdateWidget(_ProfileFormBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.fieldValues != widget.state.fieldValues) {
      _updateControllers();
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeControllers() {
    for (final field in widget.schema.fields) {
      if (field.controlName.toLowerCase() != 'dropdown') {
        final value =
            widget.state.fieldValues[field.fieldName]?.toString() ?? '';
        _controllers[field.fieldName] = TextEditingController(text: value);
      }
    }
  }

  void _updateControllers() {
    for (final field in widget.schema.fields) {
      if (field.controlName.toLowerCase() != 'dropdown') {
        final controller = _controllers[field.fieldName];
        if (controller != null) {
          final newValue =
              widget.state.fieldValues[field.fieldName]?.toString() ?? '';
          if (controller.text != newValue) {
            controller.text = newValue;
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sections = widget.schema.sections.entries.toList()
      ..sort((a, b) {
        final orderA = a.value.isNotEmpty ? a.value.first.sectionOrder ?? 0 : 0;
        final orderB = b.value.isNotEmpty ? b.value.first.sectionOrder ?? 0 : 0;
        return orderA.compareTo(orderB);
      });

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Profile overview',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Fill the candidate basic details and history.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.grey.shade700),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final entry in sections) ...[
                ProfileSectionCard(
                  title: entry.key,
                  child: Column(
                    children: entry.value
                        .map((field) => _buildField(context, field))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              for (final child in widget.schema.childSections) ...[
                _ChildSection(
                  childSection: child,
                  values: widget.state.childValues[child.tableName] ?? const [],
                ),
                const SizedBox(height: 16),
              ],
              if (widget.schema.requiresAttachment) _AttachmentPlaceholder(),
              const SizedBox(height: 12),
              PrimaryButton(
                label: 'Submit',
                isLoading: widget.state.status == ProfileStatus.submitting,
                icon: Icons.check_circle,
                onPressed: widget.onSubmit,
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildField(BuildContext context, FormFieldEntity field) {
    final value = widget.state.fieldValues[field.fieldName];
    final isDropdown = field.controlName.toLowerCase() == 'dropdown' &&
        field.options.isNotEmpty;
    final isNumber = field.type.toLowerCase() == 'number';
    final isPhone = field.fieldName == 'contactNumber' ||
        field.fieldName == 'alternateMobileNumber';

    final label = field.isRequired ? '${field.label} *' : field.label;

    if (isDropdown) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: DropdownButtonFormField<String>(
          value: value?.toString(),
          items: field.options
              .map(
                (option) => DropdownMenuItem<String>(
                  value: option.value,
                  child: Text(option.label),
                ),
              )
              .toList(),
          validator: (selected) =>
              validateDropdownField(field: field, value: selected),
          onChanged: (selected) => context.read<ProfileBloc>().add(
                ProfileFieldChanged(
                    fieldName: field.fieldName, value: selected),
              ),
          decoration: InputDecoration(labelText: label),
        ),
      );
    }

    final controller = _controllers[field.fieldName];
    if (controller == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        key: ValueKey(field.fieldName),
        controller: controller,
        enabled: field.isEditable,
        decoration: InputDecoration(
          labelText: label,
        ),
        keyboardType:
            (isNumber || isPhone) ? TextInputType.number : TextInputType.text,
        inputFormatters: isPhone
            ? [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ]
            : null,
        validator: (value) => validateTextField(
          field: field,
          value: value,
        ),
        onChanged: (text) => context.read<ProfileBloc>().add(
              ProfileFieldChanged(
                fieldName: field.fieldName,
                value: text,
              ),
            ),
      ),
    );
  }
}

class _ChildSection extends StatelessWidget {
  const _ChildSection({
    required this.childSection,
    required this.values,
  });

  final ChildSectionEntity childSection;
  final List<Map<String, dynamic>> values;

  @override
  Widget build(BuildContext context) {
    final entries = values.isEmpty ? [<String, dynamic>{}] : values;

    return ProfileSectionCard(
      title: childSection.heading,
      trailing: IconButton(
        icon: const Icon(Icons.add),
        tooltip: 'Add ${childSection.heading}',
        onPressed: () => context
            .read<ProfileBloc>()
            .add(ProfileChildEntryAdded(childSection.tableName)),
      ),
      child: Column(
        children: [
          for (var index = 0; index < entries.length; index++) ...[
            _ChildEntryCard(
              index: index,
              childSection: childSection,
              values: entries[index],
            ),
            if (index != entries.length - 1) const Divider(height: 32),
          ],
        ],
      ),
    );
  }
}

class _ChildEntryCard extends StatelessWidget {
  const _ChildEntryCard({
    required this.index,
    required this.childSection,
    required this.values,
  });

  final int index;
  final ChildSectionEntity childSection;
  final Map<String, dynamic> values;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${childSection.heading} ${index + 1}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppColors.secondary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            if (index > 0)
              TextButton.icon(
                onPressed: () => context.read<ProfileBloc>().add(
                      ProfileChildEntryRemoved(
                          childKey: childSection.tableName, index: index),
                    ),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Remove'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ...childSection.fields.map((field) {
          final label = field.isRequired ? '${field.label} *' : field.label;
          final isDropdown = field.controlName.toLowerCase() == 'dropdown' &&
              field.options.isNotEmpty;
          final value = values[field.fieldName];

          if (isDropdown) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<String>(
                value: value?.toString(),
                items: field.options
                    .map(
                      (option) => DropdownMenuItem<String>(
                        value: option.value,
                        child: Text(option.label),
                      ),
                    )
                    .toList(),
                validator: (selected) =>
                    validateDropdownField(field: field, value: selected),
                onChanged: (selected) => context.read<ProfileBloc>().add(
                      ProfileChildFieldChanged(
                        childKey: childSection.tableName,
                        index: index,
                        fieldName: field.fieldName,
                        value: selected,
                      ),
                    ),
                decoration: InputDecoration(labelText: label),
              ),
            );
          }

          final isNumber = field.type.toLowerCase() == 'number';
          final isPhone = field.fieldName == 'contactNumber' ||
              field.fieldName == 'alternateMobileNumber';

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextFormField(
              key: ValueKey(
                  '${childSection.tableName}_${field.fieldName}_$index'),
              controller: TextEditingController(text: value?.toString() ?? '')
                ..selection = TextSelection.fromPosition(
                  TextPosition(offset: (value?.toString() ?? '').length),
                ),
              decoration: InputDecoration(labelText: label),
              keyboardType: (isNumber || isPhone)
                  ? TextInputType.number
                  : TextInputType.text,
              inputFormatters: isPhone
                  ? [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ]
                  : null,
              validator: (text) => validateTextField(
                field: field,
                value: text,
              ),
              onChanged: (text) => context.read<ProfileBloc>().add(
                    ProfileChildFieldChanged(
                      childKey: childSection.tableName,
                      index: index,
                      fieldName: field.fieldName,
                      value: text,
                    ),
                  ),
            ),
          );
        }),
      ],
    );
  }
}

class _AttachmentPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ProfileSectionCard(
      title: 'Attachments',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Required resumes or certificates can be attached here once available.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.upload_file),
            label: const Text('Upload Coming Soon'),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.error, size: 48),
          const SizedBox(height: 16),
          const Text('Something went wrong'),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}

String? validateTextField({
  required FormFieldEntity field,
  String? value,
}) {
  final trimmed = value?.trim() ?? '';

  if (field.isRequired && trimmed.isEmpty) {
    return 'This field is required';
  }

  if (trimmed.isEmpty) return null;

  switch (field.fieldName) {
    case 'emailAddress':
      final emailRegex =
          RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$'); // simple but effective
      if (!emailRegex.hasMatch(trimmed)) {
        return 'Enter a valid email address';
      }
      break;
    case 'contactNumber':
    case 'alternateMobileNumber':
      final phoneRegex = RegExp(r'^\d{10}$');
      if (!phoneRegex.hasMatch(trimmed)) {
        return 'Enter a valid 10 digit mobile number';
      }
      break;
    case 'pincode':
      final pinRegex = RegExp(r'^\d{6}$');
      if (!pinRegex.hasMatch(trimmed)) {
        return 'Enter a valid 6 digit pincode';
      }
      break;
    default:
      break;
  }

  return null;
}

String? validateDropdownField({
  required FormFieldEntity field,
  String? value,
}) {
  if (field.isRequired && (value == null || value.isEmpty)) {
    return 'Please select an option';
  }
  return null;
}
