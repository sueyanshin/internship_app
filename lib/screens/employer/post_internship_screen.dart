import 'package:flutter/material.dart';
import 'package:job_app/core/extension/snackbar_extension.dart';
import 'package:job_app/core/theme/app_colors.dart';
import 'package:job_app/models/internship.dart';
import 'package:job_app/providers/app_auth_provider.dart';
import 'package:job_app/providers/internship_post_provider.dart';
import 'package:job_app/widgets/app_button.dart';
import 'package:provider/provider.dart';

class PostInternshipScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<PostInternshipScreen> createState() => _PostInternshipScreenState();
}

class _PostInternshipScreenState extends State<PostInternshipScreen> {
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _requirementsController = TextEditingController();
  final _benefitsController = TextEditingController();

  final _companyNameController = TextEditingController();
  final _companyWebsiteController = TextEditingController();
  final _companyDescController = TextEditingController();

  static const List<String> _departments = [
    'Engineering & IT',
    'Design & Creative',
    'Marketing & Content',
    'Business & Operations',
    'Finance & Accounting',
    'Human Resources',
  ];
  static const List<String> _periods = [
    '1 Month',
    '2 Months',
    '3 Months',
    '6 Months',
    'Flexible',
  ];

  static const List<String> _locations = [
    'Yangon',
    'Mandalay',
    'Naypyidaw',
    'Remote (Myanmar)',
    'International / Remote',
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _requirementsController.dispose();
    _benefitsController.dispose();
    _companyNameController.dispose();
    _companyWebsiteController.dispose();
    _companyDescController.dispose();
    super.dispose();
  }

  Future<void> publish(InternshipPostProvider provider) async {
    if (!_formKey.currentState!.validate()) return;

    final employerId = context.read<AppAuthProvider>().firebaseUser?.uid;
    if (employerId == null) return;

    final success = await provider.postInternships(
      employerId: employerId,
      jobTitle: _titleController.text,
      description: _descriptionController.text,
      requirementsText: _requirementsController.text,
      benefitsText: _benefitsController.text,

      companyName: _companyNameController.text,
      companyWebsite: _companyWebsiteController.text,
      companyDescription: _companyDescController.text,
    );

    if (!mounted) return;

    if (success) {
      context.showSnackBar("Internship published successfully");
      Navigator.pop(context);
    } else if (provider.errorMessage != null) {
      context.showSnackBar(
        provider.errorMessage!,
        backgroundColor: Colors.redAccent,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text('Post Internship')),
      body: Consumer<InternshipPostProvider>(
        builder: (context, provider, child) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: .all(16),
              children: [
                // Job details card
                _SectionCard(
                  icon: Icons.business_center_rounded,
                  title: 'Job Title',
                  children: [
                    _FieldLabel(label: 'Job Title', isRequired: true),

                    TextFormField(
                      controller: _titleController,
                      decoration: _inputDecoration(
                        "e.g. Flutter Developer Intern",
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Required' : null,
                    ),

                    const SizedBox(height: 16),

                    // Department selector
                    _FieldLabel(label: "Department", isRequired: false),

                    DropdownButtonFormField<String>(
                      initialValue: provider.selectedDepartment,
                      items: _departments
                          .map(
                            (dept) => DropdownMenuItem(
                              value: dept,
                              child: Text(dept),
                            ),
                          )
                          .toList(),
                      decoration: _inputDecoration("Select department"),
                      onChanged: provider.setDepartment,
                    ),

                    const SizedBox(height: 16),

                    // Period selector
                    _FieldLabel(label: "Internship Period", isRequired: true),

                    DropdownButtonFormField<String>(
                      initialValue: provider.selectedPeriod,
                      items: _periods
                          .map(
                            (period) => DropdownMenuItem(
                              value: period,
                              child: Text(period),
                            ),
                          )
                          .toList(),
                      decoration: _inputDecoration("Select period"),
                      onChanged: provider.setPeriod,
                      validator: (v) => v == null ? 'Required' : null,
                    ),

                    const SizedBox(height: 16),

                    // Location selector
                    _FieldLabel(label: "Location", isRequired: true),

                    DropdownButtonFormField<String>(
                      initialValue: provider.selectedLocation,
                      items: _locations
                          .map(
                            (loc) =>
                                DropdownMenuItem(value: loc, child: Text(loc)),
                          )
                          .toList(),
                      decoration: _inputDecoration("Select location"),
                      onChanged: provider.setLocation,
                      validator: (v) => v == null ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),

                    // WorkType selector

                    // Location selector
                    _FieldLabel(label: "Type", isRequired: true),
                    Row(
                      children: WorkType.values.map((type) {
                        final isSelected = type == provider.selectedWorkType;
                        return Expanded(
                          child: Padding(
                            padding: .only(
                              right: type != WorkType.hybrid ? 4 : 0,
                            ),
                            child: ChoiceChip(
                              label: SizedBox(
                                width: double.infinity,

                                child: Text(
                                  type.label,
                                  textAlign: .center,
                                  style: TextStyle(
                                    color: isSelected
                                        ? colorScheme.onPrimary
                                        : colorScheme.onSurface,
                                  ),
                                ),
                              ),
                              selected: isSelected,
                              selectedColor: colorScheme.primary,
                              backgroundColor: Colors.grey.shade100,
                              showCheckmark: false,
                              shape: RoundedRectangleBorder(
                                borderRadius: .circular(10),
                              ),
                              onSelected: (_) => provider.setWorkType(type),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 16),

                    // Number of interns
                    Row(
                      mainAxisAlignment: .spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: .start,
                          children: [
                            Icon(Icons.people_outline),
                            const SizedBox(width: 8),
                            Text(
                              'Number of Interns',
                              style: TextStyle(
                                color: Colors.black87,
                                fontWeight: .w600,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        // counter
                        Container(
                          decoration: BoxDecoration(
                            border: .all(color: Colors.grey.shade300),
                            borderRadius: .circular(20),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: provider.numberOfInterns > 1
                                    ? provider.decrementInterns
                                    : null,
                                visualDensity: .compact,
                                icon: Icon(Icons.remove, size: 18),
                              ),
                              Padding(
                                padding: .symmetric(horizontal: 12),
                                child: Text(
                                  '${provider.numberOfInterns}',
                                  style: TextStyle(
                                    fontWeight: .bold,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: provider.incrementInterns,
                                visualDensity: .compact,
                                icon: Icon(Icons.add, size: 18),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // 2. DESCRIPTION CARD
                _SectionCard(
                  icon: Icons.description,
                  title: "Description",
                  children: [
                    _FieldLabel(
                      label: 'About the internship',
                      isRequired: true,
                    ),
                    TextFormField(
                      controller: _descriptionController,
                      maxLines: 3,
                      maxLength: 1000,
                      decoration: _inputDecoration(
                        'Tell students about the role, team and what they will learn...',
                      ),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Requirements
                    _FieldLabel(
                      label: 'Requirements (comma-separated)',
                      isRequired: false,
                    ),
                    TextFormField(
                      controller: _requirementsController,
                      decoration: _inputDecoration(
                        'e.g. Basic knowledge of flutter, Computer Science',
                      ),
                    ),
                    const SizedBox(height: 16),
                    _FieldLabel(
                      label: 'Benefits (comma-separated)',
                      isRequired: false,
                    ),
                    TextFormField(
                      controller: _benefitsController,
                      decoration: _inputDecoration(
                        'e.g. Monthly stipend, Mentorship, Certificate',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 3. EXPANDABLE COMPANY INFO CARD (OPTIONAL)
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: .circular(14),
                    border: .all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: provider.toggleCompanyInfo,
                        borderRadius: .circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: .spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: .start,
                                  children: [
                                    Text(
                                      'Company Info (Optional)',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: .bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Add company name, website, or overview',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                provider.isCompanyInfoExpaned
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (provider.isCompanyInfoExpaned) ...[
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              _FieldLabel(
                                label: 'Company Name',
                                isRequired: false,
                              ),
                              TextFormField(
                                controller: _companyNameController,
                                decoration: _inputDecoration(
                                  'e.g. MTG Co. Ltd.,',
                                ),
                              ),
                              const SizedBox(height: 14),

                              _FieldLabel(label: 'Website', isRequired: false),
                              TextFormField(
                                controller: _companyWebsiteController,
                                keyboardType: TextInputType.url,
                                decoration: _inputDecoration(
                                  'https://example.com',
                                ),
                              ),

                              const SizedBox(height: 14),
                              _FieldLabel(
                                label: 'About Company',
                                isRequired: false,
                              ),
                              TextFormField(
                                controller: _companyDescController,
                                maxLines: 3,
                                decoration: _inputDecoration(
                                  'Brief overview of your team or mission...',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    title: provider.isSubmitting
                        ? 'Publishing...'
                        : 'Publish Internship',
                    onPressed: provider.isSubmitting
                        ? null
                        : () => publish(provider),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

InputDecoration _inputDecoration(String hint) {
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
    filled: true,
    fillColor: Colors.grey.shade50,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Colors.grey.shade300),
    ),
  );
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const new({required this.icon, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: .all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: .circular(14),
        border: .all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: .start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontWeight: .bold,
                  fontSize: 16,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String label;
  final bool isRequired;

  const new({required this.label, required this.isRequired});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: .w600,
            fontSize: 13.5,
          ),
          children: [
            if (isRequired)
              const TextSpan(
                text: " *",
                style: TextStyle(color: Colors.redAccent),
              ),
          ],
        ),
      ),
    );
  }
}
