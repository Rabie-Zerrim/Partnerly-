import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/partnership.dart';
import '../database/storage_helper.dart';
import '../service/profanity_filter_service.dart';
import '../service/notification_service.dart';

class PartnershipForm extends StatefulWidget {
  final Partnership? partnership;

  const PartnershipForm({
    super.key,
    this.partnership,
  });

  @override
  State<PartnershipForm> createState() => _PartnershipFormState();
}

class _PartnershipFormState extends State<PartnershipForm> {
  final _formKey = GlobalKey<FormState>();
  final _partnerNameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  String _selectedType = 'Educational Institution';
  DateTime? _selectedExpiryDate;
  bool _isCheckingProfanity = false;

  @override
  void initState() {
    super.initState();
    if (widget.partnership != null) {
      _partnerNameController.text = widget.partnership!.partnerName;
      _selectedType = widget.partnership!.partnerType;
      _descriptionController.text = widget.partnership!.description ?? '';
      _emailController.text = widget.partnership!.email ?? '';
      _phoneController.text = widget.partnership!.phone ?? '';
      _addressController.text = widget.partnership!.address ?? '';
      
      // Parse expiry date if exists
      if (widget.partnership!.expiryDate != null) {
        try {
          _selectedExpiryDate = DateTime.parse(widget.partnership!.expiryDate!);
        } catch (e) {
          _selectedExpiryDate = null;
        }
      }
    }
  }

  final List<String> _partnerTypes = [
    'Educational Institution',
    'Enterprise',
    'Organization',
    'Government Agency',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.partnership != null ? 'Edit Partnership' : 'Create Partnership',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF6D3FAD),
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Card(
                  elevation: 8,
                  shadowColor: const Color(0xFF8B5CF6).withOpacity(0.3),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.white,
                          const Color(0xFF8B5CF6).withOpacity(0.05),
                        ],
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF8B5CF6).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.business_center,
                                  color: Color(0xFF8B5CF6),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Partner Information',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF1E293B),
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'All fields marked with * are required',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 20),
                        TextFormField(
                          controller: _partnerNameController,
                          decoration: InputDecoration(
                            labelText: 'Partner Name *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 1.5),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.business, color: Color(0xFF8B5CF6)),
                            suffixIcon: _isCheckingProfanity
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: Padding(
                                      padding: EdgeInsets.all(12.0),
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                  )
                                : null,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return '⚠️ Partner name is required';
                            }
                            if (value.trim().length < 2) {
                              return '⚠️ Partner name must be at least 2 characters';
                            }
                            if (value.trim().length > 100) {
                              return '⚠️ Partner name must not exceed 100 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          value: _selectedType,
                          decoration: InputDecoration(
                            labelText: 'Partner Type *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.category, color: Color(0xFF8B5CF6)),
                          ),
                          items: _partnerTypes.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(type),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedType = value!;
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return '⚠️ Please select a partner type';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          maxLines: 4,
                          decoration: InputDecoration(
                            labelText: 'Description *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 1.5),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.description, color: Color(0xFF8B5CF6)),
                            hintText: 'Enter partnership details (minimum 10 characters)...',
                            helperText: 'Minimum 10 characters required',
                            helperStyle: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 12),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return '⚠️ Description is required';
                            }
                            if (value.trim().length < 10) {
                              return '⚠️ Description must be at least 10 characters';
                            }
                            if (value.length > 500) {
                              return '⚠️ Description must not exceed 500 characters';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Expiry Date Picker
                        InkWell(
                          onTap: () async {
                            // Parse created date to determine minimum date
                            DateTime minDate = DateTime.now();
                            if (widget.partnership != null) {
                              try {
                                final createdDate = DateTime.parse(widget.partnership!.createdAt);
                                // Expiry date must be after created date
                                minDate = createdDate.add(const Duration(days: 1));
                              } catch (e) {
                                minDate = DateTime.now();
                              }
                            }

                            final DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: _selectedExpiryDate ?? minDate.add(const Duration(days: 365)),
                              firstDate: minDate,
                              lastDate: DateTime.now().add(const Duration(days: 3650)), // 10 years
                              builder: (context, child) {
                                return Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: const ColorScheme.light(
                                      primary: Color(0xFF8B5CF6),
                                      onPrimary: Colors.white,
                                      surface: Colors.white,
                                      onSurface: Colors.black,
                                    ),
                                  ),
                                  child: child!,
                                );
                              },
                            );
                            if (picked != null) {
                              // Validate that the picked date is not in the past (when editing)
                              if (widget.partnership != null && picked.isBefore(DateTime.now().subtract(const Duration(hours: 1)))) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('⚠️ Cannot set expiry date in the past when editing'),
                                      backgroundColor: Colors.red,
                                      duration: Duration(seconds: 3),
                                    ),
                                  );
                                }
                                return;
                              }
                              setState(() {
                                _selectedExpiryDate = picked;
                              });
                            }
                          },
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Expiry Date *',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
                              ),
                              errorBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Colors.red, width: 1.5),
                              ),
                              filled: true,
                              fillColor: Colors.grey.shade50,
                              prefixIcon: const Icon(Icons.calendar_today, color: Color(0xFF8B5CF6)),
                              suffixIcon: const Icon(Icons.arrow_drop_down, color: Color(0xFF8B5CF6)),
                              helperText: widget.partnership != null 
                                  ? 'When editing, date must be today or later'
                                  : 'Must be after the creation date',
                              helperStyle: const TextStyle(color: Color(0xFF8B5CF6), fontSize: 12),
                              errorText: _selectedExpiryDate == null && _formKey.currentState?.validate() == false
                                  ? '⚠️ Expiry date is required'
                                  : null,
                            ),
                            child: Text(
                              _selectedExpiryDate != null
                                  ? DateFormat('MMM dd, yyyy').format(_selectedExpiryDate!)
                                  : 'Select expiry date',
                              style: TextStyle(
                                color: _selectedExpiryDate != null ? Colors.black87 : Colors.grey[600],
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            labelText: 'Email *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 1.5),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.email, color: Color(0xFF8B5CF6)),
                            hintText: 'example@domain.com',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return '⚠️ Email is required';
                            }
                            final emailRegex = RegExp(
                              r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$'
                            );
                            if (!emailRegex.hasMatch(value.trim())) {
                              return '⚠️ Please enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: InputDecoration(
                            labelText: 'Phone *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 1.5),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.phone, color: Color(0xFF8B5CF6)),
                            hintText: '+1234567890',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return '⚠️ Phone number is required';
                            }
                            // Remove spaces and dashes for validation
                            final cleanedPhone = value.replaceAll(RegExp(r'[\s-]'), '');
                            final phoneRegex = RegExp(r'^\+?[0-9]{8,15}$');
                            if (!phoneRegex.hasMatch(cleanedPhone)) {
                              return '⚠️ Please enter a valid phone number (8-15 digits)';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _addressController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            labelText: 'Address *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 1.5),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(color: Colors.grey.shade300, width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Color(0xFF8B5CF6), width: 2),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: Colors.red, width: 1.5),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            prefixIcon: const Icon(Icons.location_on, color: Color(0xFF8B5CF6)),
                            hintText: 'Enter full address...',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return '⚠️ Address is required';
                            }
                            if (value.length > 200) {
                              return '⚠️ Address must not exceed 200 characters';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isCheckingProfanity ? null : () async {
                      // Check if expiry date is selected
                      if (_selectedExpiryDate == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('⚠️ Please select an expiry date'),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 2),
                          ),
                        );
                        return;
                      }

                      // When editing, prevent setting expiry date in the past
                      if (widget.partnership != null && _selectedExpiryDate!.isBefore(DateTime.now().subtract(const Duration(hours: 1)))) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('⚠️ Cannot update partnership with expiry date in the past'),
                            backgroundColor: Colors.red,
                            duration: Duration(seconds: 3),
                          ),
                        );
                        return;
                      }

                      if (_formKey.currentState!.validate()) {
                        // Check for profanity in partner name
                        setState(() {
                          _isCheckingProfanity = true;
                        });

                        final profanityCheck = await ProfanityFilterService.checkProfanity(
                          _partnerNameController.text,
                        );

                        setState(() {
                          _isCheckingProfanity = false;
                        });

                        if (profanityCheck.hasProfanity) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '⚠️ Partner name contains inappropriate content. '
                                  'Suggested: ${profanityCheck.censoredText}',
                                ),
                                backgroundColor: Colors.red,
                                duration: const Duration(seconds: 4),
                              ),
                            );
                          }
                          return;
                        }

                        final partnership = Partnership(
                          id: widget.partnership?.id,
                          partnerName: _partnerNameController.text.trim(),
                          partnerType: _selectedType,
                          status: widget.partnership?.status ?? 'Active',
                          description: _descriptionController.text.trim(),
                          email: _emailController.text.trim(),
                          phone: _phoneController.text.trim(),
                          address: _addressController.text.trim(),
                          createdAt: widget.partnership?.createdAt ??
                              DateTime.now().toIso8601String(),
                          expiryDate: _selectedExpiryDate!.toIso8601String(),
                          isArchived: widget.partnership?.isArchived ?? false,
                        );

                        if (widget.partnership != null) {
                          await StorageHelper.instance.updatePartnership(partnership);
                        } else {
                          await StorageHelper.instance.createPartnership(partnership);
                          // Send notification for new partnership
                          await NotificationService().notifyPartnershipCreated(partnership);
                        }

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text(widget.partnership != null
                                      ? 'Partnership updated successfully!'
                                      : 'Partnership created successfully!'),
                                ],
                              ),
                              backgroundColor: Colors.green,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          );
                          Navigator.of(context).pop();
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B5CF6),
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 5,
                      shadowColor: const Color(0xFF8B5CF6).withOpacity(0.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.partnership != null ? Icons.check_circle : Icons.add_circle,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.partnership != null ? 'Update Partnership' : 'Create Partnership',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _partnerNameController.dispose();
    _descriptionController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }
}
