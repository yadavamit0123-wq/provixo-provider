import 'package:edemand_partner/app/generalImports.dart';
import 'package:flutter/material.dart';

class GstBillingScreen extends StatefulWidget {
  const GstBillingScreen({super.key});

  static Route<GstBillingScreen> route(RouteSettings routeSettings) {
    return CupertinoPageRoute(
      builder: (_) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => FetchGstProfileCubit()..fetchGstProfile()),
          BlocProvider(create: (_) => SaveGstProfileCubit()),
          BlocProvider(
            create: (_) => FetchGstInvoicesCubit()..fetchGstInvoices(),
          ),
        ],
        child: const GstBillingScreen(),
      ),
    );
  }

  @override
  State<GstBillingScreen> createState() => _GstBillingScreenState();
}

class _GstBillingScreenState extends State<GstBillingScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ScrollController _scrollController = ScrollController();

  final TextEditingController _legalNameController = TextEditingController();
  final TextEditingController _panController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _gstinController = TextEditingController();
  final TextEditingController _previousTurnoverController =
      TextEditingController();
  final TextEditingController _currentTurnoverController =
      TextEditingController();

  GstProfile? _profile;
  String _operatingState = '';
  String _gstRegistered = '0';
  String _annualTurnover = '';
  final Set<String> _selectedCategoryIds = {};
  bool _formFilled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _legalNameController.dispose();
    _panController.dispose();
    _addressController.dispose();
    _gstinController.dispose();
    _previousTurnoverController.dispose();
    _currentTurnoverController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.isEndReached()) {
      if (context.read<FetchGstInvoicesCubit>().hasMoreData()) {
        context.read<FetchGstInvoicesCubit>().fetchMoreGstInvoices();
      }
    }
  }

  void _fillForm(GstProfile profile) {
    _profile = profile;
    _legalNameController.text = profile.legalName ?? '';
    _panController.text = profile.pan ?? '';
    _addressController.text = profile.address ?? '';
    _gstinController.text = profile.gstin ?? '';
    _previousTurnoverController.text = profile.previousFyTurnover ?? '';
    _currentTurnoverController.text = profile.currentFyTurnover ?? '';
    _operatingState = profile.operatingState ?? '';
    _gstRegistered = profile.gstRegistered == '1' ? '1' : '0';
    _annualTurnover = profile.annualTurnoverDeclaration ?? '';
    _selectedCategoryIds
      ..clear()
      ..addAll(profile.serviceCategories);
    _formFilled = true;
  }

  String? _required(String? value, String fieldKey) {
    if (value == null || value.trim().isEmpty) {
      return 'fieldRequiredMsg'
          .translate(context: context)
          .replaceAll('{fieldName}', fieldKey.translate(context: context));
    }
    return null;
  }

  Future<void> _pickOperatingState() async {
    final states = _profile?.states ?? [];
    if (states.isEmpty) return;
    final result = await UiUtils.showModelBottomSheets(
      context: context,
      child: SelectableListBottomSheet(
        bottomSheetTitle: 'operatingState',
        itemList: [
          for (final state in states)
            {
              'id': state,
              'title': state,
              'isSelected': state == _operatingState,
            },
        ],
      ),
    );
    if (result is Map && (result['selectedItemId'] ?? '').toString().isNotEmpty) {
      setState(() {
        _operatingState = result['selectedItemId'].toString();
      });
    }
  }

  Future<void> _pickCategories() async {
    final categories = _profile?.categories ?? [];
    final selected = Set<String>.from(_selectedCategoryIds);
    await UiUtils.showModelBottomSheets(
      context: context,
      child: StatefulBuilder(
        builder: (context, setSheetState) {
          return BottomSheetLayout(
            title: 'serviceCategories',
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CustomContainer(
                  constraints: BoxConstraints(
                    maxHeight: context.screenHeight * 0.5,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      final isSelected = selected.contains(category.id);
                      return CustomInkWellContainer(
                        onTap: () {
                          setSheetState(() {
                            if (isSelected) {
                              selected.remove(category.id);
                            } else {
                              selected.add(category.id);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: CustomText(
                                  category.name,
                                  fontSize: 14,
                                  color: context.colorScheme.blackColor,
                                ),
                              ),
                              CustomCheckBox(
                                value: isSelected,
                                onChanged: (_) {
                                  setSheetState(() {
                                    if (isSelected) {
                                      selected.remove(category.id);
                                    } else {
                                      selected.add(category.id);
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                CloseAndConfirmButton(
                  addBottomPadding: false,
                  closeButtonPressed: () => Navigator.pop(context),
                  confirmButtonPressed: () {
                    setState(() {
                      _selectedCategoryIds
                        ..clear()
                        ..addAll(selected);
                    });
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _saveProfile() {
    UiUtils.removeFocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_operatingState.trim().isEmpty) {
      UiUtils.showMessage(
        context,
        'saveOperatingStateNotice'.translate(context: context),
        ToastificationType.warning,
      );
      return;
    }
    if (_gstRegistered == '1' && _gstinController.text.trim().isEmpty) {
      UiUtils.showMessage(
        context,
        'fieldRequiredMsg'
            .translate(context: context)
            .replaceAll('{fieldName}', 'gstin'.translate(context: context)),
        ToastificationType.warning,
      );
      return;
    }
    if (_annualTurnover.trim().isEmpty) {
      UiUtils.showMessage(
        context,
        'fieldRequiredMsg'
            .translate(context: context)
            .replaceAll(
              '{fieldName}',
              'annualTurnoverDeclaration'.translate(context: context),
            ),
        ToastificationType.warning,
      );
      return;
    }

    context.read<SaveGstProfileCubit>().saveGstProfile(
      parameters: {
        'legal_name': _legalNameController.text.trim(),
        'pan': _panController.text.trim().toUpperCase(),
        'operating_state': _operatingState.trim(),
        'address': _addressController.text.trim(),
        'gst_registered': _gstRegistered,
        'gstin': _gstRegistered == '1' ? _gstinController.text.trim() : '',
        'previous_fy_turnover': _previousTurnoverController.text.trim(),
        'current_fy_turnover': _currentTurnoverController.text.trim(),
        'service_categories': _selectedCategoryIds.join(','),
        'annual_turnover_declaration': _annualTurnover,
      },
    );
  }

  String _categoryLabel() {
    final categories = _profile?.categories ?? [];
    final names = categories
        .where((c) => _selectedCategoryIds.contains(c.id))
        .map((c) => c.name)
        .toList();
    if (names.isEmpty) {
      return 'selectCategories'.translate(context: context);
    }
    return names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primaryColor,
      appBar: UiUtils.getSimpleAppBar(
        context: context,
        title: 'gstBilling'.translate(context: context),
        statusBarColor: context.colorScheme.secondaryColor,
        elevation: 1,
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<FetchGstProfileCubit, FetchGstProfileState>(
            listener: (context, state) {
              if (state is FetchGstProfileSuccess) {
                setState(() => _fillForm(state.profile));
              }
            },
          ),
          BlocListener<SaveGstProfileCubit, SaveGstProfileState>(
            listener: (context, state) {
              if (state is SaveGstProfileSuccess) {
                UiUtils.showMessage(
                  context,
                  state.message.isNotEmpty
                      ? state.message
                      : 'gstProfileSaved'.translate(context: context),
                  ToastificationType.success,
                );
                context.read<FetchGstProfileCubit>().fetchGstProfile();
              }
              if (state is SaveGstProfileFailure) {
                UiUtils.showMessage(
                  context,
                  state.errorMessage,
                  ToastificationType.error,
                );
              }
            },
          ),
        ],
        child: BlocBuilder<FetchGstProfileCubit, FetchGstProfileState>(
          builder: (context, state) {
            if (state is FetchGstProfileInProgress && !_formFilled) {
              return const Center(child: CustomCircularProgressIndicator());
            }
            if (state is FetchGstProfileFailure && !_formFilled) {
              return Center(
                child: ErrorContainer(
                  errorMessage: state.errorMessage,
                  onTapRetry: () {
                    context.read<FetchGstProfileCubit>().fetchGstProfile();
                  },
                ),
              );
            }
            return CustomRefreshIndicator(
              onRefresh: () async {
                await context.read<FetchGstProfileCubit>().fetchGstProfile();
                await context.read<FetchGstInvoicesCubit>().fetchGstInvoices();
              },
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_profile != null && !_profile!.isGstToggleOn)
                      _notice(
                        'gstOffNotice'.translate(context: context),
                      ),
                    if (_profile != null && !_profile!.hasOperatingState)
                      _notice(
                        'saveOperatingStateNotice'.translate(context: context),
                      ),
                    _buildProfileForm(context),
                    const SizedBox(height: 20),
                    CustomText(
                      'commissionInvoices'.translate(context: context),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: context.colorScheme.blackColor,
                    ),
                    const SizedBox(height: 10),
                    _buildInvoiceList(context),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _notice(String text) {
    return CustomContainer(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      color: context.colorScheme.secondaryColor,
      borderRadius: UiUtils.borderRadiusOf10,
      child: CustomText(
        text,
        fontSize: 13,
        color: context.colorScheme.blackColor,
      ),
    );
  }

  Widget _buildProfileForm(BuildContext context) {
    return Form(
      key: _formKey,
      child: CustomContainer(
        padding: const EdgeInsets.all(12),
        color: context.colorScheme.secondaryColor,
        borderRadius: UiUtils.borderRadiusOf10,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomText(
              'gstProfile'.translate(context: context),
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: context.colorScheme.blackColor,
            ),
            const SizedBox(height: 12),
            CustomTextFormField(
              controller: _legalNameController,
              hintText: 'legalName'.translate(context: context),
              validator: (value) => _required(value, 'legalName'),
            ),
            CustomTextFormField(
              controller: _panController,
              hintText: 'pan'.translate(context: context),
              textCapitalization: TextCapitalization.characters,
              validator: (value) => _required(value, 'pan'),
            ),
            CustomFormDropdown(
              onTap: _pickOperatingState,
              initialTitle: 'operatingState'.translate(context: context),
              selectedValue: _operatingState.isEmpty ? null : _operatingState,
              validator: (_) => _operatingState.trim().isEmpty
                  ? 'fieldRequiredMsg'
                        .translate(context: context)
                        .replaceAll(
                          '{fieldName}',
                          'operatingState'.translate(context: context),
                        )
                  : null,
            ),
            const SizedBox(height: 12),
            CustomTextFormField(
              controller: _addressController,
              hintText: 'addressLbl'.translate(context: context),
              minLines: 2,
              validator: (value) => _required(value, 'addressLbl'),
            ),
            CustomText(
              'gstStatus'.translate(context: context),
              fontSize: 14,
              color: context.colorScheme.blackColor,
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: CustomText(
                      'gstNotRegistered'.translate(context: context),
                      fontSize: 13,
                    ),
                    value: '0',
                    groupValue: _gstRegistered,
                    onChanged: (value) {
                      setState(() => _gstRegistered = value ?? '0');
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: CustomText(
                      'gstRegistered'.translate(context: context),
                      fontSize: 13,
                    ),
                    value: '1',
                    groupValue: _gstRegistered,
                    onChanged: (value) {
                      setState(() => _gstRegistered = value ?? '1');
                    },
                  ),
                ),
              ],
            ),
            if (_gstRegistered == '1')
              CustomTextFormField(
                controller: _gstinController,
                hintText: 'gstin'.translate(context: context),
                textCapitalization: TextCapitalization.characters,
                validator: (value) => _required(value, 'gstin'),
              ),
            CustomTextFormField(
              controller: _previousTurnoverController,
              hintText: 'previousFyTurnover'.translate(context: context),
              textInputType: TextInputType.number,
              validator: (value) => _required(value, 'previousFyTurnover'),
            ),
            CustomTextFormField(
              controller: _currentTurnoverController,
              hintText: 'currentFyTurnover'.translate(context: context),
              textInputType: TextInputType.number,
              validator: (value) => _required(value, 'currentFyTurnover'),
            ),
            CustomFormDropdown(
              onTap: _pickCategories,
              initialTitle: 'serviceCategories'.translate(context: context),
              selectedValue: _categoryLabel(),
            ),
            const SizedBox(height: 12),
            CustomText(
              'annualTurnoverDeclaration'.translate(context: context),
              fontSize: 14,
              color: context.colorScheme.blackColor,
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: CustomText(
                'turnoverBelow20Lakh'.translate(context: context),
                fontSize: 13,
              ),
              value: 'below_20_lakh',
              groupValue: _annualTurnover,
              onChanged: (value) {
                setState(() => _annualTurnover = value ?? '');
              },
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: CustomText(
                'turnover20To40Lakh'.translate(context: context),
                fontSize: 13,
              ),
              value: '20_to_40_lakh',
              groupValue: _annualTurnover,
              onChanged: (value) {
                setState(() => _annualTurnover = value ?? '');
              },
            ),
            RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: CustomText(
                'turnoverAbove40Lakh'.translate(context: context),
                fontSize: 13,
              ),
              value: 'above_40_lakh',
              groupValue: _annualTurnover,
              onChanged: (value) {
                setState(() => _annualTurnover = value ?? '');
              },
            ),
            const SizedBox(height: 8),
            _readOnlyRow(
              'bankVerification'.translate(context: context),
              (_profile?.isBankVerified ?? false)
                  ? 'bankVerified'.translate(context: context)
                  : 'bankVerificationIncomplete'.translate(context: context),
            ),
            if (!(_profile?.isBankVerified ?? false))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: CustomText(
                  'addBankDetailsInProfile'.translate(context: context),
                  fontSize: 12,
                  color: context.colorScheme.lightGreyColor,
                ),
              ),
            const SizedBox(height: 8),
            _readOnlyRow(
              'tcsEligible'.translate(context: context),
              (_profile?.tcsEligible == '1')
                  ? 'yes'.translate(context: context)
                  : 'no'.translate(context: context),
            ),
            if ((_profile?.kycStatus ?? '').isNotEmpty) ...[
              const SizedBox(height: 8),
              _readOnlyRow(
                'kycStatus'.translate(context: context),
                _profile!.kycStatus!,
              ),
            ],
            const SizedBox(height: 16),
            BlocBuilder<SaveGstProfileCubit, SaveGstProfileState>(
              builder: (context, saveState) {
                return CustomRoundedButton(
                  widthPercentage: 1,
                  backgroundColor: context.colorScheme.accentColor,
                  showBorder: false,
                  buttonTitle: 'saveGstProfile'.translate(context: context),
                  onTap: saveState is SaveGstProfileInProgress
                      ? null
                      : _saveProfile,
                  child: saveState is SaveGstProfileInProgress
                      ? const CustomCircularProgressIndicator()
                      : null,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _readOnlyRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: CustomText(
            label,
            fontSize: 13,
            color: context.colorScheme.lightGreyColor,
          ),
        ),
        CustomText(
          value,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: context.colorScheme.blackColor,
        ),
      ],
    );
  }

  Widget _buildInvoiceList(BuildContext context) {
    return BlocBuilder<FetchGstInvoicesCubit, FetchGstInvoicesState>(
      builder: (context, state) {
        if (state is FetchGstInvoicesInProgress) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CustomCircularProgressIndicator()),
          );
        }
        if (state is FetchGstInvoicesFailure) {
          return ErrorContainer(
            errorMessage: state.errorMessage,
            onTapRetry: () {
              context.read<FetchGstInvoicesCubit>().fetchGstInvoices();
            },
          );
        }
        if (state is FetchGstInvoicesSuccess) {
          if (state.invoices.isEmpty) {
            return CustomText(
              'noCommissionInvoices'.translate(context: context),
              fontSize: 13,
              color: context.colorScheme.lightGreyColor,
            );
          }
          return Column(
            children: [
              ...state.invoices.map(_invoiceCard),
              if (state.isLoadingMore)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: CustomCircularProgressIndicator(),
                ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _invoiceCard(GstCommissionInvoice invoice) {
    return CustomContainer(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      color: context.colorScheme.secondaryColor,
      borderRadius: UiUtils.borderRadiusOf10,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: CustomText(
                  invoice.invoiceNo ?? '',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.colorScheme.blackColor,
                ),
              ),
              CustomText(
                invoice.invoiceDate ?? '',
                fontSize: 12,
                color: context.colorScheme.lightGreyColor,
              ),
            ],
          ),
          const SizedBox(height: 6),
          _readOnlyRow(
            'orderID'.translate(context: context),
            invoice.orderId ?? '',
          ),
          _readOnlyRow(
            'commission'.translate(context: context),
            (invoice.gstCommissionAmount ?? '0')
                .replaceAll(',', '')
                .priceFormat(context),
          ),
          if (ProviderGstHelper.isPositive(invoice.gstCommissionCgst))
            _readOnlyRow(
              'commissionCgst'.translate(context: context),
              invoice.gstCommissionCgst!.replaceAll(',', '').priceFormat(context),
            ),
          if (ProviderGstHelper.isPositive(invoice.gstCommissionSgst))
            _readOnlyRow(
              'commissionSgst'.translate(context: context),
              invoice.gstCommissionSgst!.replaceAll(',', '').priceFormat(context),
            ),
          if (ProviderGstHelper.isPositive(invoice.gstCommissionIgst))
            _readOnlyRow(
              'commissionIgst'.translate(context: context),
              invoice.gstCommissionIgst!.replaceAll(',', '').priceFormat(context),
            ),
          if (ProviderGstHelper.isPositive(invoice.tcsAmount))
            _readOnlyRow(
              'tcs'.translate(context: context),
              invoice.tcsAmount!.replaceAll(',', '').priceFormat(context),
            ),
          _readOnlyRow(
            'providerPayout'.translate(context: context),
            (invoice.gstProviderPayout ?? '0')
                .replaceAll(',', '')
                .priceFormat(context),
          ),
          if ((invoice.status ?? '').isNotEmpty)
            _readOnlyRow(
              'statusLbl'.translate(context: context),
              invoice.status!,
            ),
        ],
      ),
    );
  }
}
