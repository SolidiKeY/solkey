# Coverage of the solc test suite

Every upstream test in `test/libsolidity/semanticTests/` and `test/libsolidity/smtCheckerTests/`
of [`ethereum/solidity`](https://github.com/ethereum/solidity) ends in exactly one place:

1. **ported**: a function in `keyext.solidity.examples/semantics/Solc*.sol` names it in a
   `/// solc:` line; it closes and runs on the EVM without a failing `assert`;
2. **open**: named only in `semantics/open/` (or `negative/no-clean-tail/`): true on the EVM but
   does not close, with an `// open:` reason (defects are in `docs/bugs.md`);
3. **not ported**: listed below with one reason.

Upstream commit: `e671d67492d8d5f6ad2bb4cec722face81676c9e`

`scripts/solc-coverage.sh` checks it: it fails when a test is unaccounted for, a file row repeats
or names a ported test, a path does not exist upstream, or a reason is not one of the categories.
A `/// solc:` path the upstream deleted is written `PATH (deleted upstream in SHA)`.

## Reasons

| Reason | Meaning |
|---|---|
| `unsupported: <construct>` | the construct does not load or has no rule; found by loading a port attempt with `./run-key.sh --no-prove` |
| `compiler-only` | the claim is about ABI encoding, codegen, gas, the optimizer, cleanup of dirty bits, storage layout or the EVM version |
| `test-harness` | the claim is about isoltest itself: raw calldata, harness-set balances, logs, external sources |
| `no-claim` | nothing to assert: no `assert`, or only asserts the SMTChecker refutes |
| `duplicate of <path>` | the same claim is already ported from `<path>` |
| `solc-warning` | the faithful code draws a solc warning (or error) `SolcWrapperTest` does not tolerate |

A directory row (ending in `/`) covers every test below it that has no more specific place: a
ported or open test, a file row, or a deeper directory row.

## Counts

| Place | Tests |
|---|---|
| ported (closes) | 962 |
| open | 107 |
| unsupported | 1176 |
| no-claim | 415 |
| compiler-only | 246 |
| test-harness | 53 |
| duplicate | 30 |
| solc-warning | 11 |
| **total** | **3000** |

Most common `unsupported` constructs (tests):

| Construct | Tests |
|---|---|
| `bytes`, `bytesN` and `string` types | 341 |
| inline assembly | 185 |
| `this` | 99 |
| function types | 74 |
| string literals | 74 |
| multi-source files and imports | 65 |
| events | 54 |
| contract creation | 29 |
| `block`/`tx`/`gasleft`/`msg.data` | 25 |
| custom errors | 23 |
| inline array literals | 21 |
| struct constructors | 19 |
| `keccak256`/`abi`/precompiles | 15 |
| `super` | 15 |
| user-defined operators | 14 |

## Not ported

| Path | Reason |
|---|---|
| `semanticTests/abicoder/` | compiler-only |
| `semanticTests/arithmetics/check_var_init.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/array/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/array/array_function_pointers.sol` | unsupported: function types |
| `semanticTests/array/evm_exceptions_out_of_band_access.sol` | unsupported: `this` |
| `semanticTests/array/function_array_cross_calls.sol` | unsupported: function types |
| `semanticTests/array/function_memory_array.sol` | unsupported: function types |
| `semanticTests/array/inline_array_return.sol` | unsupported: inline array literals |
| `semanticTests/array/inline_array_singleton.sol` | unsupported: inline array literals |
| `semanticTests/array/inline_array_storage_to_memory_conversion_ints.sol` | unsupported: inline array literals |
| `semanticTests/array/reusing_memory.sol` | unsupported: `this` |
| `semanticTests/array/string_allocation_bug.sol` | unsupported: string literals |
| `semanticTests/array/string_literal_assign_to_storage_bytes.sol` | unsupported: string literals |
| `semanticTests/array/strings_in_struct.sol` | unsupported: string literals |
| `semanticTests/array/copying/array_copy_cleanup_uint128.sol` | unsupported: inline assembly |
| `semanticTests/array/copying/array_copy_cleanup_uint40.sol` | unsupported: inline assembly |
| `semanticTests/array/copying/array_copy_clear_storage_packed.sol` | unsupported: inline assembly |
| `semanticTests/array/copying/array_of_function_external_storage_to_storage_dynamic.sol` | unsupported: function types |
| `semanticTests/array/copying/array_of_function_external_storage_to_storage_dynamic_different_mutability.sol` | unsupported: function types |
| `semanticTests/array/copying/array_of_struct_calldata_to_storage.sol` | compiler-only |
| `semanticTests/array/copying/array_of_struct_memory_to_storage.sol` | compiler-only |
| `semanticTests/array/copying/array_of_structs_containing_arrays_calldata_to_storage.sol` | compiler-only |
| `semanticTests/array/copying/array_of_structs_containing_arrays_memory_to_storage.sol` | unsupported: inline array literals |
| `semanticTests/array/copying/cleanup_during_multi_element_per_slot_copy.sol` | unsupported: inline array literals |
| `semanticTests/array/copying/copy_function_internal_storage_array.sol` | unsupported: function types |
| `semanticTests/array/copying/copy_internal_function_array_set_in_constructor.sol` | unsupported: function types |
| `semanticTests/array/copying/copy_internal_function_array_to_storage.sol` | unsupported: function types |
| `semanticTests/array/copying/elements_of_nested_array_of_structs_calldata_to_storage.sol` | duplicate of semanticTests/array/copying/elements_of_nested_array_of_structs_memory_to_storage.sol |
| `semanticTests/array/copying/function_type_array_to_storage.sol` | unsupported: function types |
| `semanticTests/array/copying/nested_array_element_storage_to_memory.sol` | unsupported: inline array literals |
| `semanticTests/array/copying/nested_array_of_structs_calldata_to_storage.sol` | duplicate of semanticTests/array/copying/nested_array_of_structs_memory_to_storage.sol |
| `semanticTests/array/copying/nested_array_of_structs_storage_to_storage.sol` | unsupported: named arguments |
| `semanticTests/array/copying/nested_array_of_structs_with_nested_array_from_storage_to_memory.sol` | unsupported: inline array literals |
| `semanticTests/array/copying/nested_array_storage_to_memory.sol` | unsupported: inline array literals |
| `semanticTests/array/delete/delete_storage_array_packed.sol` | unsupported: inline assembly |
| `semanticTests/array/indexAccess/inline_array_index_access_ints.sol` | unsupported: inline array literals |
| `semanticTests/array/indexAccess/inline_array_index_access_strings.sol` | unsupported: inline array literals |
| `semanticTests/array/pop/array_pop_array_transition.sol` | unsupported: inline array literals |
| `semanticTests/array/pop/array_pop_uint16_transition.sol` | compiler-only |
| `semanticTests/array/pop/array_pop_uint24_transition.sol` | compiler-only |
| `semanticTests/array/slices/` | unsupported: calldata array slices |
| `semanticTests/array/slices/array_slice_calldata_as_argument_of_external_calls.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/builtinFunctions/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/builtinFunctions/erc7201_equivalent_solidity_spec.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_equivalent_solidity_spec_comptime.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_layout_specifier_slot_match_comptime.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_overflow_expression.sol` | unsupported: string literals |
| `semanticTests/builtinFunctions/erc7201_param_abi_encode.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_param_array_string_literal.sol` | unsupported: string literals |
| `semanticTests/builtinFunctions/erc7201_param_locations.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_param_pure_function.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_param_string_concat.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_param_string_literal_with_escaped_chars.sol` | unsupported: string literals |
| `semanticTests/builtinFunctions/erc7201_param_ternary_operator.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_param_unicode_string_literal.sol` | unsupported: string literals |
| `semanticTests/builtinFunctions/erc7201_param_unicode_string_variable.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_param_with_zero_last_byte_of_inner_hash.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/builtinFunctions/erc7201_param_with_zero_last_byte_of_inner_hash_comptime.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/cleanup/` | compiler-only |
| `semanticTests/constants/asm_address_constant_regression.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constants/asm_constant_file_level.sol` | unsupported: inline assembly |
| `semanticTests/constants/assign_type_info.sol` | unsupported: `type(C)` members |
| `semanticTests/constants/constant_read_unchecked_then_checked.sol` | duplicate of semanticTests/constants/constant_read_checked_then_unchecked.sol |
| `semanticTests/constants/constant_read_via_external_call_from_unchecked.sol` | unsupported: `this` |
| `semanticTests/constants/constant_string.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constants/constant_string_at_file_level.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constants/constants_at_file_level_referencing.sol` | unsupported: multi-source files and imports |
| `semanticTests/constants/consteval_array_length.sol` | unsupported: constant expression as array length |
| `semanticTests/constants/function_unreferenced.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constants/same_constants_different_files.sol` | unsupported: multi-source files and imports |
| `semanticTests/constructor/bytes_in_constructors_packer.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constructor/bytes_in_constructors_unpacker.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constructor/callvalue_check.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constructor/constructor_arguments_external.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constructor/constructor_function_argument.sol` | compiler-only |
| `semanticTests/constructor/constructor_function_complex.sol` | unsupported: function types |
| `semanticTests/constructor/evm_exceptions_in_constructor_call_fail.sol` | unsupported: string literals |
| `semanticTests/constructor/functions_called_by_constructor_through_dispatch.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/constructor/no_callvalue_check.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/constructor/payable_constructor.sol` | test-harness |
| `semanticTests/constructor/store_function_in_constructor.sol` | unsupported: function types |
| `semanticTests/constructor/store_function_in_constructor_packed.sol` | unsupported: function types |
| `semanticTests/constructor/store_internal_unused_function_in_constructor.sol` | unsupported: function types |
| `semanticTests/constructor/store_internal_unused_library_function_in_constructor.sol` | unsupported: function types |
| `semanticTests/conversions/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/conversions/function_type_array_to_storage.sol` | unsupported: function types |
| `semanticTests/deployedCodeExclusion/` | compiler-only |
| `semanticTests/ecrecover/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/ecrecover/failing_ecrecover_invalid_input.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/ecrecover/failing_ecrecover_invalid_input_asm.sol` | unsupported: inline assembly |
| `semanticTests/enums/invalid_enum_logged.sol` | unsupported: events |
| `semanticTests/errors/` | unsupported: custom errors |
| `semanticTests/errors/error_selector.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/errors/error_static_calldata_uint_array_and_dynamic_array.sol` | compiler-only |
| `semanticTests/errors/error_throw_from_module_via_member_access.sol` | unsupported: multi-source files and imports |
| `semanticTests/errors/errors_by_parameter_type.sol` | unsupported: function types |
| `semanticTests/errors/panic_via_import.sol` | unsupported: multi-source files and imports |
| `semanticTests/errors/require_custom_error_and_string_literal_revert_strings_strip.sol` | unsupported: string literals |
| `semanticTests/errors/require_different_errors_same_parameters.sol` | unsupported: string literals |
| `semanticTests/errors/require_error_evaluation_order_3.sol` | unsupported: string literals |
| `semanticTests/errors/require_error_function_pointer_parameter.sol` | unsupported: function types |
| `semanticTests/errors/require_error_multiple_arguments.sol` | unsupported: string literals |
| `semanticTests/errors/require_error_named_parameters.sol` | unsupported: named arguments |
| `semanticTests/errors/require_error_named_parameters_implicit_string_conversions.sol` | unsupported: string literals |
| `semanticTests/errors/require_error_named_parameters_literal_conversions.sol` | unsupported: string literals |
| `semanticTests/errors/require_error_named_parameters_stack_misalignment.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/errors/require_error_string_literal.sol` | unsupported: string literals |
| `semanticTests/errors/require_error_string_memory.sol` | unsupported: string literals |
| `semanticTests/errors/require_error_uint256.sol` | unsupported: function types |
| `semanticTests/errors/revert_error_named_parameters_implicit_string_conversions.sol` | unsupported: string literals |
| `semanticTests/errors/revert_error_named_parameters_literal_conversions.sol` | unsupported: string literals |
| `semanticTests/errors/using_structs.sol` | unsupported: string literals |
| `semanticTests/errors/via_import.sol` | unsupported: multi-source files and imports |
| `semanticTests/events/` | unsupported: events |
| `semanticTests/expressions/bit_operators.sol` | unsupported: inline assembly |
| `semanticTests/expressions/bytes_comparison.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/expressions/conditional_expression_functions.sol` | unsupported: function types |
| `semanticTests/expressions/module_from_ternary_expression.sol` | unsupported: multi-source files and imports |
| `semanticTests/expressions/uncalled_address_transfer_send.sol` | unsupported: `this` |
| `semanticTests/externalContracts/` | unsupported: multi-source files and imports |
| `semanticTests/externalContracts/FixedFeeRegistrar.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/externalContracts/deposit_contract.sol` | solc-warning |
| `semanticTests/externalContracts/snark.sol` | solc-warning |
| `semanticTests/externalContracts/_base64/base64_inline_asm.sol` | unsupported: libraries |
| `semanticTests/externalContracts/_base64/base64_no_inline_asm.sol` | unsupported: libraries |
| `semanticTests/externalContracts/_prbmath/PRBMathCommon.sol` | unsupported: libraries |
| `semanticTests/externalContracts/_stringutils/stringutils.sol` | unsupported: libraries |
| `semanticTests/externalSource/` | test-harness |
| `semanticTests/fallback/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/fallback/short_data_calls_fallback.sol` | test-harness |
| `semanticTests/fallback/short_data_reverts_without_fallback.sol` | test-harness |
| `semanticTests/freeFunctions/free_namesake_contract_function.sol` | duplicate of smtCheckerTests/file_level/free_namesake_contract_function.sol |
| `semanticTests/freeFunctions/free_runtimecode.sol` | unsupported: `type(C)` members |
| `semanticTests/freeFunctions/import.sol` | unsupported: multi-source files and imports |
| `semanticTests/freeFunctions/libraries_from_free.sol` | unsupported: libraries |
| `semanticTests/freeFunctions/new_operator.sol` | unsupported: contract creation |
| `semanticTests/freeFunctions/overloads.sol` | unsupported: string literals |
| `semanticTests/functionCall/bare_call_no_returndatacopy.sol` | unsupported: tuple from a non-call expression |
| `semanticTests/functionCall/call_attached_library_function_on_function.sol` | unsupported: function types |
| `semanticTests/functionCall/call_attached_library_function_on_storage_variable.sol` | unsupported: named arguments |
| `semanticTests/functionCall/call_attached_library_function_on_string.sol` | unsupported: address and function members (`.balance`, `.code`, `.address`, `.selector`) |
| `semanticTests/functionCall/call_function_returning_function.sol` | unsupported: function types |
| `semanticTests/functionCall/call_function_returning_nothing_via_pointer.sol` | unsupported: function types |
| `semanticTests/functionCall/call_internal_function_with_multislot_arguments_via_pointer.sol` | unsupported: function types |
| `semanticTests/functionCall/call_options_overload.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/functionCall/calldata_and_memory_arguments.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionCall/calldata_argument_external_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionCall/calldata_argument_internal_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionCall/calldata_argument_internal_library_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionCall/calldata_argument_internal_multi_static_array_v2.sol` | unsupported: `this` |
| `semanticTests/functionCall/calling_nonexisting_contract_throws.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/functionCall/calling_uninitialized_function.sol` | unsupported: function types |
| `semanticTests/functionCall/calling_uninitialized_function_in_detail.sol` | unsupported: function types |
| `semanticTests/functionCall/calling_uninitialized_function_through_array.sol` | unsupported: inline assembly |
| `semanticTests/functionCall/creation_function_call_no_args.sol` | unsupported: contract creation |
| `semanticTests/functionCall/creation_function_call_with_args.sol` | unsupported: contract creation |
| `semanticTests/functionCall/creation_function_call_with_salt.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/functionCall/delegatecall_return_value.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionCall/external_call.sol` | unsupported: `this` |
| `semanticTests/functionCall/external_call_at_construction_time.sol` | unsupported: `this` |
| `semanticTests/functionCall/external_call_dynamic_returndata.sol` | unsupported: `this` |
| `semanticTests/functionCall/external_call_to_nonexisting.sol` | unsupported: interfaces |
| `semanticTests/functionCall/external_call_to_nonexisting_debugstrings.sol` | unsupported: interfaces |
| `semanticTests/functionCall/external_call_value.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/functionCall/failed_create.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/functionCall/file_level_call_via_module.sol` | unsupported: multi-source files and imports |
| `semanticTests/functionCall/gas_and_value_basic.sol` | unsupported: `this` |
| `semanticTests/functionCall/member_accessors.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionCall/precompile_extcodesize_check.sol` | unsupported: interfaces |
| `semanticTests/functionCall/return_size_bigger_than_expected.sol` | unsupported: inline assembly |
| `semanticTests/functionCall/return_size_shorter_than_expected.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionCall/send_zero_ether.sol` | unsupported: contract creation |
| `semanticTests/functionCall/value_test.sol` | test-harness |
| `semanticTests/functionCall/inheritance/base_overload.sol` | duplicate of semanticTests/functionCall/inheritance/base_base_overload.sol |
| `semanticTests/functionCall/inheritance/call_base.sol` | duplicate of semanticTests/functionCall/inheritance/call_base_base.sol |
| `semanticTests/functionCall/inheritance/call_base_explicit.sol` | duplicate of semanticTests/functionCall/inheritance/call_base_base_explicit.sol |
| `semanticTests/functionCall/inheritance/super_skip_unimplemented_in_abstract_contract.sol` | unsupported: `super` |
| `semanticTests/functionCall/inheritance/super_skip_unimplemented_in_interface.sol` | unsupported: `super` |
| `semanticTests/functionSelector/function_selector_via_contract_name.sol` | compiler-only |
| `semanticTests/functionTypes/` | unsupported: function types |
| `semanticTests/functionTypes/address_member.sol` | unsupported: address and function members (`.balance`, `.code`, `.address`, `.selector`) |
| `semanticTests/functionTypes/comparison_operators_for_external_functions.sol` | unsupported: `this` |
| `semanticTests/functionTypes/function_type_library_internal.sol` | unsupported: function-type parameters |
| `semanticTests/functionTypes/inline_array_with_value_call_option.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/functionTypes/internal_function_pointer_with_calldata_args.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionTypes/pass_function_types_externally.sol` | unsupported: `this` |
| `semanticTests/functionTypes/selector_1.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionTypes/selector_2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionTypes/selector_assignment_expression.sol` | unsupported: `this` |
| `semanticTests/functionTypes/selector_expression_side_effect.sol` | unsupported: address and function members (`.balance`, `.code`, `.address`, `.selector`) |
| `semanticTests/functionTypes/selector_ternary.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionTypes/selector_ternary_function_pointer_from_function_call.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/functionTypes/stack_height_check_on_adding_gas_variable_to_function.sol` | unsupported: `this` |
| `semanticTests/getters/bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/getters/mapping_of_string.sol` | unsupported: string literals |
| `semanticTests/getters/string_and_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/getters/struct_with_bytes.sol` | unsupported: string literals |
| `semanticTests/getters/struct_with_bytes_simple.sol` | unsupported: string literals |
| `semanticTests/getters/transient_value_types.sol` | unsupported: `this` |
| `semanticTests/getters/transient_value_types_multi_frame_call.sol` | unsupported: `this` |
| `semanticTests/immutable/getter.sol` | duplicate of semanticTests/immutable/assign_at_declaration.sol |
| `semanticTests/immutable/getter_call_in_constructor.sol` | unsupported: `this` |
| `semanticTests/immutable/immutable_signed.sol` | unsupported: string literals |
| `semanticTests/immutable/immutable_tag_too_large_bug.sol` | unsupported: string literals |
| `semanticTests/immutable/internal_function_pointer.sol` | unsupported: function types |
| `semanticTests/immutable/multi_creation.sol` | unsupported: state variable shadowing across contracts |
| `semanticTests/immutable/small_types_in_reverse.sol` | unsupported: inline array literals |
| `semanticTests/immutable/use_scratch.sol` | compiler-only |
| `semanticTests/inheritance/address_overload_resolution.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/inheritance/base_access_to_function_type_variables.sol` | unsupported: function types |
| `semanticTests/inheritance/constructor_inheritance_init_order.sol` | duplicate of smtCheckerTests/inheritance/constructor_uses_function_base.sol |
| `semanticTests/inheritance/constructor_inheritance_init_order_2.sol` | duplicate of smtCheckerTests/inheritance/constructor_uses_function_base.sol |
| `semanticTests/inheritance/constructor_inheritance_init_order_3_legacy.sol` | compiler-only |
| `semanticTests/inheritance/constructor_inheritance_init_order_3_viaIR.sol` | compiler-only |
| `semanticTests/inheritance/inherited_function_calldata_calldata_interface.sol` | unsupported: contract creation |
| `semanticTests/inheritance/inherited_function_calldata_memory.sol` | unsupported: `this` |
| `semanticTests/inheritance/inherited_function_calldata_memory_interface.sol` | unsupported: contract creation |
| `semanticTests/inheritance/inherited_function_through_dispatch.sol` | unsupported: function types |
| `semanticTests/inheritance/interface_inheritance_conversions.sol` | unsupported: `this` |
| `semanticTests/inheritance/member_notation_ctor.sol` | unsupported: multi-source files and imports |
| `semanticTests/inheritance/super_in_constructor.sol` | unsupported: `super` |
| `semanticTests/inheritance/super_in_constructor_assignment.sol` | unsupported: function types |
| `semanticTests/inheritance/super_overload.sol` | unsupported: `super` |
| `semanticTests/inheritance/value_for_constructor.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/inlineAssembly/` | unsupported: inline assembly |
| `semanticTests/interfaceID/` | compiler-only |
| `semanticTests/isoltestTesting/` | test-harness |
| `semanticTests/libraries/attached_internal_library_function_accepting_calldata.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/attached_internal_library_function_accepting_calldata_v2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/attached_internal_library_function_returning_calldata.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/attached_public_library_function_accepting_calldata.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/attached_public_library_function_returning_calldata.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/external_call_with_function_pointer_parameter.sol` | unsupported: function types |
| `semanticTests/libraries/internal_library_function_attached_to_contract.sol` | unsupported: libraries |
| `semanticTests/libraries/internal_library_function_attached_to_external_function_type.sol` | unsupported: function types |
| `semanticTests/libraries/internal_library_function_attached_to_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/internal_library_function_attached_to_interface.sol` | unsupported: libraries |
| `semanticTests/libraries/internal_library_function_attached_to_internal_function_type.sol` | unsupported: function types |
| `semanticTests/libraries/internal_library_function_attached_to_internal_function_type_named_selector.sol` | unsupported: function types |
| `semanticTests/libraries/internal_library_function_attached_to_literal.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/internal_library_function_attached_to_string_accepting_memory.sol` | unsupported: string literals |
| `semanticTests/libraries/internal_library_function_attached_to_string_accepting_storage.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/internal_library_function_pointer.sol` | unsupported: function types |
| `semanticTests/libraries/internal_types_in_library.sol` | unsupported: string literals |
| `semanticTests/libraries/library_address.sol` | unsupported: function types |
| `semanticTests/libraries/library_address_simple.sol` | unsupported: function types |
| `semanticTests/libraries/library_address_via_module.sol` | unsupported: multi-source files and imports |
| `semanticTests/libraries/library_delegatecall_guard_pure.sol` | unsupported: inline assembly |
| `semanticTests/libraries/library_delegatecall_guard_view_needed.sol` | unsupported: inline assembly |
| `semanticTests/libraries/library_delegatecall_guard_view_not_needed.sol` | unsupported: inline assembly |
| `semanticTests/libraries/library_delegatecall_guard_view_staticcall.sol` | unsupported: libraries |
| `semanticTests/libraries/library_enum_as_an_expression.sol` | unsupported: a library type name as an expression statement |
| `semanticTests/libraries/library_function_selectors.sol` | unsupported: tuple from a non-call expression |
| `semanticTests/libraries/library_function_selectors_struct.sol` | unsupported: inline assembly |
| `semanticTests/libraries/library_references_preserve.sol` | unsupported: state variable shadowing across contracts |
| `semanticTests/libraries/library_return_struct_with_mapping.sol` | unsupported: inline assembly |
| `semanticTests/libraries/library_staticcall_delegatecall.sol` | unsupported: `this` |
| `semanticTests/libraries/library_stray_values.sol` | unsupported: function types |
| `semanticTests/libraries/library_struct_as_an_expression.sol` | unsupported: a library type name as an expression statement |
| `semanticTests/libraries/using_for_by_name.sol` | unsupported: named arguments |
| `semanticTests/libraries/using_for_named_parameters.sol` | unsupported: named arguments |
| `semanticTests/libraries/using_for_overload.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/libraries/using_library_structs.sol` | unsupported: string literals |
| `semanticTests/literals/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/literals/denominations_in_array_sizes.sol` | unsupported: string literals |
| `semanticTests/memoryManagement/` | unsupported: inline assembly |
| `semanticTests/metaTypes/name_other_contract.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/modifiers/` | compiler-only |
| `semanticTests/multiSource/` | unsupported: multi-source files and imports |
| `semanticTests/operators/shifts/` | unsupported: inline assembly |
| `semanticTests/operators/shifts/shift_bytes_cleanup.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/operators/shifts/shift_bytes_cleanup_viaYul.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/operators/shifts/shift_right_negative_lvalue_signextend_int16_v2.sol` | compiler-only |
| `semanticTests/operators/shifts/shift_right_negative_lvalue_signextend_int32_v2.sol` | compiler-only |
| `semanticTests/operators/shifts/shift_right_negative_lvalue_signextend_int8_v2.sol` | compiler-only |
| `semanticTests/operators/userDefined/` | unsupported: user-defined operators |
| `semanticTests/operators/userDefined/all_possible_user_defined_value_types_with_operators.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/operators/userDefined/operator_evaluation_order.sol` | unsupported: events |
| `semanticTests/operators/userDefined/operator_making_pure_external_call.sol` | unsupported: inline assembly |
| `semanticTests/operators/userDefined/operator_making_view_external_call.sol` | unsupported: inline assembly |
| `semanticTests/operators/userDefined/operator_parameter_and_return_cleanup_between_calls.sol` | unsupported: inline assembly |
| `semanticTests/operators/userDefined/operator_parameter_cleanup.sol` | unsupported: inline assembly |
| `semanticTests/operators/userDefined/operator_return_parameter_cleanup.sol` | unsupported: inline assembly |
| `semanticTests/optimizer/` | compiler-only |
| `semanticTests/receive/ether_and_data.sol` | test-harness |
| `semanticTests/revertStrings/` | compiler-only |
| `semanticTests/revertStrings/bubble.sol` | unsupported: string literals |
| `semanticTests/revertStrings/empty_v2.sol` | unsupported: string literals |
| `semanticTests/revertStrings/function_entry_checks_v2.sol` | unsupported: identifiers with `$` or reserved names |
| `semanticTests/revertStrings/library_non_view_call.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/revertStrings/short_input_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/revertStrings/transfer.sol` | unsupported: string literals |
| `semanticTests/revertStrings/unknown_sig_no_fallback.sol` | test-harness |
| `semanticTests/reverts/` | unsupported: inline assembly |
| `semanticTests/reverts/revert_return_area.sol` | unsupported: string literals |
| `semanticTests/saltedCreate/prediction_example.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/saltedCreate/salted_create.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/saltedCreate/salted_create_with_value.sol` | unsupported: `this` |
| `semanticTests/shanghai/evmone_support.sol` | compiler-only |
| `semanticTests/shanghai/push0.sol` | compiler-only |
| `semanticTests/smoke/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/smoke/constructor.sol` | unsupported: `this` |
| `semanticTests/smoke/failure.sol` | unsupported: string literals |
| `semanticTests/smoke/multiline_comments.sol` | duplicate of semanticTests/smoke/multiline.sol |
| `semanticTests/specialFunctions/abi_encode_with_signature_from_string.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/specialFunctions/abi_functions_member_access.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `semanticTests/specialFunctions/keccak256_optimized.sol` | unsupported: string literals |
| `semanticTests/state/` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `semanticTests/state/blobhash.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/state/block_slotnum_post_amsterdam.sol` | solc-warning |
| `semanticTests/state/blockhash_basic.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/state/msg_data.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/state/msg_sender.sol` | test-harness |
| `semanticTests/state/msg_sig.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/state/uncalled_blobhash.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/state/uncalled_blockhash.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/storage/chop_sign_bits.sol` | unsupported: inline array literals |
| `semanticTests/storage/complex_accessors.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/storage/delete_overlapping_transient_after_storage_array_delete_different_base_type.sol` | unsupported: inline array literals |
| `semanticTests/storage/delete_overlapping_transient_after_storage_array_pop_same_base_type.sol` | unsupported: inline assembly |
| `semanticTests/storage/delete_overlapping_transient_after_storage_struct_delete_same_value_type.sol` | unsupported: struct constructors |
| `semanticTests/storage/delete_overlapping_transient_before_storage_array_delete_different_base_type.sol` | unsupported: inline array literals |
| `semanticTests/storage/delete_overlapping_transient_before_storage_array_partial_assignment_same_base_type.sol` | unsupported: inline array literals |
| `semanticTests/storage/delete_overlapping_transient_before_storage_struct_delete_same_value_type.sol` | unsupported: struct constructors |
| `semanticTests/storage/empty_nonempty_empty.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/storage/mapping_string_key.sol` | unsupported: string literals |
| `semanticTests/storage/packed_functions.sol` | unsupported: function types |
| `semanticTests/storage/packed_storage_structs_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/storage/storage_boundary_array_and_partial_assignment_with_layout.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_array_assignment.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_array_copy.sol` | unsupported: inline array literals |
| `semanticTests/storage/storage_boundary_array_delete.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_array_delete_overlapping_variable.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_array_packing_not_overlapping_variable.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_array_partial_assignment.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_delete_overflow_bug.sol` | unsupported: large array length |
| `semanticTests/storage/storage_boundary_packed_array.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_struct_array_mixed_types.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_struct_array_multislot.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_boundary_struct_array_packed.sol` | unsupported: inline assembly |
| `semanticTests/storage/storage_packed_array_copy.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/storageLayoutSpecifier/` | compiler-only |
| `semanticTests/strings/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/strings/empty_storage_string.sol` | unsupported: custom errors |
| `semanticTests/structs/array_of_recursive_struct.sol` | unsupported: inline array literals |
| `semanticTests/structs/copy_recursive_struct_deep_tree_stack_limit_evmasm.sol` | compiler-only |
| `semanticTests/structs/copy_recursive_struct_deep_tree_stack_limit_ssa_cfg.sol` | compiler-only |
| `semanticTests/structs/copy_recursive_struct_deep_tree_stack_limit_via_ir.sol` | compiler-only |
| `semanticTests/structs/copy_recursive_struct_disjoint_at_storage_end.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_recursive_struct_disjoint_copy_memory_growth.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_recursive_struct_memory_to_storage.sol` | compiler-only |
| `semanticTests/structs/copy_recursive_struct_memory_to_storage_nested.sol` | compiler-only |
| `semanticTests/structs/copy_recursive_struct_memory_to_storage_shared_subtree.sol` | compiler-only |
| `semanticTests/structs/copy_recursive_struct_overlap_length_mul_overflow_reverts.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_recursive_struct_overlap_member_offset_wraps.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_at_storage_end.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_recursive_struct_overlap_target_contains_source_with_bytes_member.sol` | unsupported: string literals |
| `semanticTests/structs/copy_recursive_struct_overlap_wrapping_span.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_recursive_struct_source_contains_target_at_storage_end.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_recursive_struct_wrapping_span_static_array.sol` | unsupported: inline assembly |
| `semanticTests/structs/copy_struct_with_nested_array_from_calldata_to_memory.sol` | unsupported: struct parameters |
| `semanticTests/structs/copy_struct_with_nested_array_from_calldata_to_storage.sol` | unsupported: struct parameters |
| `semanticTests/structs/copy_struct_with_nested_array_from_memory_to_memory.sol` | unsupported: struct parameters |
| `semanticTests/structs/copy_struct_with_nested_struct_from_calldata_to_memory.sol` | unsupported: struct parameters |
| `semanticTests/structs/event.sol` | unsupported: events |
| `semanticTests/structs/function_type_copy.sol` | unsupported: function types |
| `semanticTests/structs/global.sol` | unsupported: struct parameters |
| `semanticTests/structs/lone_struct_array_type.sol` | unsupported: type-only expression statements |
| `semanticTests/structs/memory_struct_named_constructor.sol` | unsupported: struct constructors |
| `semanticTests/structs/msg_data_to_struct_member_copy.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/structs/multislot_struct_allocation.sol` | unsupported: function types |
| `semanticTests/structs/nested_struct_allocation.sol` | unsupported: struct constructors |
| `semanticTests/structs/recursive_struct_2.sol` | unsupported: inline assembly |
| `semanticTests/structs/simple_struct_allocation.sol` | unsupported: struct constructors |
| `semanticTests/structs/struct_constructor_nested.sol` | unsupported: struct constructors |
| `semanticTests/structs/struct_containing_bytes_copy_and_delete.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/structs/struct_copy_calldata_to_memory_nested_bytes_v2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/structs/struct_copy_calldata_to_memory_nested_dynamic_array_v2.sol` | unsupported: struct parameters |
| `semanticTests/structs/struct_copy_calldata_to_memory_nested_static_array_v2.sol` | unsupported: struct parameters |
| `semanticTests/structs/struct_copy_calldata_to_memory_tuple.sol` | unsupported: struct parameters |
| `semanticTests/structs/struct_copy_calldata_to_memory_v2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/structs/struct_copy_calldata_to_storage_nested_dynamic_array_v2.sol` | unsupported: struct parameters |
| `semanticTests/structs/struct_copy_calldata_to_storage_v2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/structs/struct_memory_to_storage_function_ptr.sol` | unsupported: function types |
| `semanticTests/structs/struct_named_constructor.sol` | unsupported: named arguments |
| `semanticTests/structs/struct_referencing.sol` | unsupported: libraries |
| `semanticTests/structs/struct_storage_to_memory_function_ptr.sol` | unsupported: function types |
| `semanticTests/tryCatch/create.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/tryCatch/invalid_error_encoding.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/tryCatch/lowLevel.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/tryCatch/malformed_error.sol` | unsupported: inline assembly |
| `semanticTests/tryCatch/malformed_panic.sol` | unsupported: inline assembly |
| `semanticTests/tryCatch/malformed_panic_2.sol` | unsupported: inline assembly |
| `semanticTests/tryCatch/malformed_panic_3.sol` | unsupported: inline assembly |
| `semanticTests/tryCatch/malformed_panic_4.sol` | unsupported: inline assembly |
| `semanticTests/tryCatch/return_function.sol` | unsupported: function types |
| `semanticTests/tryCatch/structuredAndLowLevel.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/tryCatch/try_catch_library_call.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/types/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/types/external_function_to_address.sol` | unsupported: `this` |
| `semanticTests/types/mapping_contract_key.sol` | unsupported: interface-typed mapping keys |
| `semanticTests/types/mapping_contract_key_getter.sol` | unsupported: interface-typed mapping keys |
| `semanticTests/types/mapping_contract_key_library.sol` | unsupported: interface-typed mapping keys |
| `semanticTests/types/mapping_enum_key_getter_v2.sol` | unsupported: `this` |
| `semanticTests/underscore/as_function.sol` | unsupported: a function named `_` |
| `semanticTests/uninitializedFunctionPointer/` | unsupported: function types |
| `semanticTests/userDefinedValueType/abicodec.sol` | unsupported: tuple from a non-call expression |
| `semanticTests/userDefinedValueType/assembly_access_bytes2_abicoder_v2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/userDefinedValueType/calldata.sol` | unsupported: string literals |
| `semanticTests/userDefinedValueType/calldata_to_storage.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/userDefinedValueType/cleanup.sol` | unsupported: inline assembly |
| `semanticTests/userDefinedValueType/dirty_slot.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/userDefinedValueType/dirty_uint8_read.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/userDefinedValueType/erc20.sol` | unsupported: events |
| `semanticTests/userDefinedValueType/fixedpoint.sol` | solc-warning |
| `semanticTests/userDefinedValueType/immutable_signed.sol` | unsupported: string literals |
| `semanticTests/userDefinedValueType/in_parenthesis.sol` | unsupported: parenthesized type names |
| `semanticTests/userDefinedValueType/memory_to_storage.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/userDefinedValueType/multisource.sol` | unsupported: multi-source files and imports |
| `semanticTests/userDefinedValueType/multisource_module.sol` | unsupported: multi-source files and imports |
| `semanticTests/userDefinedValueType/ownable.sol` | unsupported: custom errors |
| `semanticTests/userDefinedValueType/parameter.sol` | unsupported: inline assembly |
| `semanticTests/userDefinedValueType/storage_layout.sol` | unsupported: inline assembly |
| `semanticTests/userDefinedValueType/storage_layout_struct.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/userDefinedValueType/storage_signed.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/userDefinedValueType/wrap_unwrap.sol` | unsupported: type conversion in this position |
| `semanticTests/using/` | unsupported: multi-source files and imports |
| `semanticTests/using/library_on_interface.sol` | unsupported: libraries |
| `semanticTests/using/private_library_function.sol` | unsupported: libraries |
| `semanticTests/variables/delete_transient_state_variable_non_zero_offset.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/variables/public_state_overridding_dynamic_struct.sol` | unsupported: string literals |
| `semanticTests/variables/public_state_overridding_mapping_to_dynamic_struct.sol` | unsupported: string literals |
| `semanticTests/variables/storing_invalid_boolean.sol` | unsupported: events |
| `semanticTests/variables/transient_function_type_state_variable.sol` | unsupported: function types |
| `semanticTests/variables/transient_state_address_variable_members.sol` | unsupported: address and function members (`.balance`, `.code`, `.address`, `.selector`) |
| `semanticTests/variables/transient_state_enum_variable.sol` | unsupported: `this` |
| `semanticTests/variables/transient_state_variable.sol` | unsupported: `this` |
| `semanticTests/variables/transient_state_variable_cleanup_assignment.sol` | unsupported: inline assembly |
| `semanticTests/variables/transient_state_variable_cleanup_tstore.sol` | unsupported: inline assembly |
| `semanticTests/variables/transient_state_variable_slot_inline_assembly.sol` | unsupported: inline assembly |
| `semanticTests/variables/transient_state_variable_udvt.sol` | unsupported: `this` |
| `semanticTests/various/address_code.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/address_code_complex.sol` | unsupported: inline assembly |
| `semanticTests/various/balance.sol` | unsupported: `this` |
| `semanticTests/various/byte_optimization_bug.sol` | unsupported: inline assembly |
| `semanticTests/various/code_access_content.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/code_access_create.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/code_access_padding.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/code_access_runtime.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/code_length.sol` | unsupported: inline assembly |
| `semanticTests/various/code_length_contract_member.sol` | unsupported: address and function members (`.balance`, `.code`, `.address`, `.selector`) |
| `semanticTests/various/codebalance_assembly.sol` | unsupported: inline assembly |
| `semanticTests/various/codehash.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/codehash_assembly.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/contract_binary_dependencies.sol` | compiler-only |
| `semanticTests/various/crazy_elementary_typenames_on_stack.sol` | solc-warning |
| `semanticTests/various/create_calldata.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/create_random.sol` | unsupported: `this` |
| `semanticTests/various/cross_contract_types.sol` | unsupported: named arguments |
| `semanticTests/various/destructuring_assignment.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/different_call_type_transient.sol` | unsupported: state variable shadowing across contracts |
| `semanticTests/various/erc20.sol` | unsupported: events |
| `semanticTests/various/external_types_in_calls.sol` | unsupported: contract creation |
| `semanticTests/various/gasleft_decrease.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `semanticTests/various/inline_tuple_with_rational_numbers.sol` | unsupported: inline array literals |
| `semanticTests/various/iszero_bnot_correct.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/literal_empty_string.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/many_subassemblies.sol` | unsupported: call options `{value: ..}` |
| `semanticTests/various/memory_overwrite.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/negative_stack_height.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/selfdestruct_post_cancun.sol` | unsupported: `selfdestruct` |
| `semanticTests/various/selfdestruct_post_cancun_multiple_beneficiaries.sol` | unsupported: `selfdestruct` |
| `semanticTests/various/selfdestruct_post_cancun_redeploy.sol` | unsupported: events |
| `semanticTests/various/selfdestruct_pre_cancun.sol` | unsupported: `selfdestruct` |
| `semanticTests/various/selfdestruct_pre_cancun_multiple_beneficiaries.sol` | unsupported: `selfdestruct` |
| `semanticTests/various/selfdestruct_pre_cancun_redeploy.sol` | unsupported: events |
| `semanticTests/various/senders_balance.sol` | unsupported: address and function members (`.balance`, `.code`, `.address`, `.selector`) |
| `semanticTests/various/skip_dynamic_types.sol` | unsupported: tuple from a non-call expression |
| `semanticTests/various/skip_dynamic_types_for_static_arrays_with_dynamic_elements.sol` | unsupported: inline array literals |
| `semanticTests/various/skip_dynamic_types_for_structs.sol` | unsupported: string literals |
| `semanticTests/various/staticcall_for_view_and_pure.sol` | unsupported: interfaces |
| `semanticTests/various/storage_string_as_mapping_key_without_variable.sol` | unsupported: string literals |
| `semanticTests/various/store_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/string_tuples.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/various/super.sol` | unsupported: `super` |
| `semanticTests/various/super_alone.sol` | unsupported: `super` |
| `semanticTests/various/super_parentheses.sol` | unsupported: `super` |
| `semanticTests/various/transient_storage_reentrancy_lock.sol` | unsupported: string literals |
| `semanticTests/various/tuples.sol` | unsupported: tuple from a non-call expression |
| `semanticTests/various/write_storage_external.sol` | unsupported: `this` |
| `semanticTests/viaYul/comparison.sol` | unsupported: string literals |
| `semanticTests/viaYul/copy_struct_invalid_ir_bug.sol` | unsupported: function types |
| `semanticTests/viaYul/delete.sol` | unsupported: function types |
| `semanticTests/viaYul/dirty_calldata_struct.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/dirty_memory_dynamic_array.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/dirty_memory_int32.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/dirty_memory_static_array.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/dirty_memory_struct.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/dirty_memory_uint32.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/empty_return_corrupted_free_memory_pointer.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/exp_literals_success.sol` | duplicate of semanticTests/viaYul/exp_literals.sol |
| `semanticTests/viaYul/function_address.sol` | unsupported: address and function members (`.balance`, `.code`, `.address`, `.selector`) |
| `semanticTests/viaYul/function_entry_checks.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/function_pointers.sol` | unsupported: function types |
| `semanticTests/viaYul/function_selector.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/keccak.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/mapping_string_key.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/memory_struct_allow.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/msg_sender.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/negation_bug.sol` | solc-warning |
| `semanticTests/viaYul/require.sol` | unsupported: string literals |
| `semanticTests/viaYul/return_and_convert.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/simple_inline_asm.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/smoke_test.sol` | test-harness |
| `semanticTests/viaYul/ssa_cfg_late_phi_spill.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/ssa_cfg_spilled_loop_carried_values.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/ssa_cfg_spilled_phi_loop.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/stack_limit_evader_mutual_recursion.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `semanticTests/viaYul/string_format.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/string_literals.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/unary_fixedbytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/unary_operations.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/various_inline_asm.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/virtual_functions.sol` | duplicate of semanticTests/virtualFunctions/virtual_function_calls.sol |
| `semanticTests/viaYul/cleanup/checked_arithmetic.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/cleanup/comparison.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/conditional/conditional_tuple.sol` | unsupported: tuple from a non-call expression |
| `semanticTests/viaYul/conversion/` | unsupported: inline assembly |
| `semanticTests/viaYul/conversion/explicit_cast_function_call.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/conversion/explicit_string_bytes_calldata_cast.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/conversion/function_cast.sol` | unsupported: function types |
| `semanticTests/viaYul/storage/` | unsupported: `bytes`, `bytesN` and `string` types |
| `semanticTests/viaYul/storage/dirty_storage_dynamic_array.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/storage/dirty_storage_static_array.sol` | unsupported: inline assembly |
| `semanticTests/viaYul/storage/dirty_storage_struct.sol` | unsupported: inline assembly |
| `semanticTests/virtualFunctions/internal_virtual_function_calls_through_dispatch.sol` | unsupported: function types |
| `smtCheckerTests/abi/` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/abi/abi_decode_1_tuple.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_array_slice.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_array_slice_2.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_call_simple_1.sol` | unsupported: function types |
| `smtCheckerTests/abi/abi_encode_function.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_packed_array_slice.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_packed_array_slice_2.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_with_selector_array_slice.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_with_selector_array_slice_2.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_with_selector_hash.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_with_selector_simple.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_with_selector_vs_sig.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_with_sig_array_slice.sol` | no-claim |
| `smtCheckerTests/abi/abi_encode_with_sig_array_slice_2.sol` | no-claim |
| `smtCheckerTests/array_members/` | no-claim |
| `smtCheckerTests/array_members/array_push_string_literal.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/array_members/push_as_lhs_and_rhs_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/array_members/push_as_lhs_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/array_members/push_as_lhs_bytes_2d.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/array_members/push_overflow_1_safe.sol` | duplicate of smtCheckerTests/array_members/push_overflow_1_safe_no_overflow_assumption.sol |
| `smtCheckerTests/array_members/push_overflow_2_safe.sol` | duplicate of smtCheckerTests/array_members/push_overflow_2_safe_no_overflow_assumption.sol |
| `smtCheckerTests/blockchain_state/` | unsupported: `this` |
| `smtCheckerTests/blockchain_state/balance_non_zero.sol` | no-claim |
| `smtCheckerTests/blockchain_state/balance_receive_3.sol` | no-claim |
| `smtCheckerTests/blockchain_state/balance_spend_2.sol` | no-claim |
| `smtCheckerTests/blockchain_state/balance_zero.sol` | no-claim |
| `smtCheckerTests/blockchain_state/balance_zero_2.sol` | no-claim |
| `smtCheckerTests/blockchain_state/balance_zero_3.sol` | no-claim |
| `smtCheckerTests/blockchain_state/balance_zero_4.sol` | no-claim |
| `smtCheckerTests/blockchain_state/decreasing_balance.sol` | no-claim |
| `smtCheckerTests/blockchain_state/library_public_1.sol` | no-claim |
| `smtCheckerTests/blockchain_state/library_public_2.sol` | no-claim |
| `smtCheckerTests/blockchain_state/library_public_3.sol` | no-claim |
| `smtCheckerTests/blockchain_state/library_public_4.sol` | no-claim |
| `smtCheckerTests/blockchain_state/transfer_2.sol` | no-claim |
| `smtCheckerTests/bytes_concat/` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/complex/` | no-claim |
| `smtCheckerTests/control_flow/` | no-claim |
| `smtCheckerTests/crypto/` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/crypto/crypto_functions_compare_hashes.sol` | no-claim |
| `smtCheckerTests/crypto/crypto_functions_fail.sol` | no-claim |
| `smtCheckerTests/crypto/crypto_functions_not_same.sol` | no-claim |
| `smtCheckerTests/crypto/crypto_functions_same_input_over_state_same_output_fail.sol` | no-claim |
| `smtCheckerTests/deployment/deploy_trusted.sol` | unsupported: contract creation |
| `smtCheckerTests/deployment/deploy_trusted_addresses.sol` | unsupported: `this` |
| `smtCheckerTests/deployment/deploy_trusted_flow.sol` | unsupported: shadowing a built-in |
| `smtCheckerTests/deployment/deploy_trusted_state_flow.sol` | unsupported: contract creation |
| `smtCheckerTests/deployment/deploy_trusted_state_flow_2.sol` | unsupported: contract creation |
| `smtCheckerTests/deployment/deploy_trusted_state_flow_3.sol` | no-claim |
| `smtCheckerTests/deployment/deploy_trusted_state_flow_4.sol` | no-claim |
| `smtCheckerTests/deployment/deploy_untrusted.sol` | no-claim |
| `smtCheckerTests/deployment/deploy_untrusted_addresses.sol` | no-claim |
| `smtCheckerTests/deployment/deploy_untrusted_erase_storage_constraints.sol` | no-claim |
| `smtCheckerTests/deployment/deployment_trusted_with_value_1.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/call_abstract_constructor_trusted_1.sol` | unsupported: state variable shadowing across contracts |
| `smtCheckerTests/external_calls/call_abstract_constructor_trusted_2.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `smtCheckerTests/external_calls/call_abstract_trusted_1.sol` | unsupported: state variable shadowing across contracts |
| `smtCheckerTests/external_calls/call_abstract_trusted_2.sol` | unsupported: `keccak256`/`abi`/precompiles |
| `smtCheckerTests/external_calls/call_abstract_trusted_3.sol` | unsupported: state variable shadowing across contracts |
| `smtCheckerTests/external_calls/call_constructor_1.sol` | unsupported: string literals |
| `smtCheckerTests/external_calls/call_constructor_2.sol` | unsupported: string literals |
| `smtCheckerTests/external_calls/call_mutex.sol` | unsupported: string literals |
| `smtCheckerTests/external_calls/call_mutex_unsafe.sol` | no-claim |
| `smtCheckerTests/external_calls/call_reentrancy_1.sol` | no-claim |
| `smtCheckerTests/external_calls/call_reentrancy_view.sol` | unsupported: tuple from a non-call expression |
| `smtCheckerTests/external_calls/call_return_1.sol` | no-claim |
| `smtCheckerTests/external_calls/call_return_2.sol` | no-claim |
| `smtCheckerTests/external_calls/call_safe.sol` | unsupported: tuple from a non-call expression |
| `smtCheckerTests/external_calls/call_with_value_1.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/call_with_value_2.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/call_with_value_3.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external.sol` | no-claim |
| `smtCheckerTests/external_calls/external_call_extra_parentheses_1.sol` | no-claim |
| `smtCheckerTests/external_calls/external_call_extra_parentheses_2.sol` | no-claim |
| `smtCheckerTests/external_calls/external_call_from_constructor_1.sol` | no-claim |
| `smtCheckerTests/external_calls/external_call_from_constructor_1_trusted.sol` | unsupported: shadowing a built-in |
| `smtCheckerTests/external_calls/external_call_from_constructor_2.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_from_constructor_2_trusted.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_from_constructor_3.sol` | no-claim |
| `smtCheckerTests/external_calls/external_call_from_constructor_3_trusted.sol` | unsupported: shadowing a built-in |
| `smtCheckerTests/external_calls/external_call_from_constructor_reentrancy_1.sol` | unsupported: interfaces |
| `smtCheckerTests/external_calls/external_call_indirect_1.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_indirect_2.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_indirect_3.sol` | unsupported: shadowing a built-in |
| `smtCheckerTests/external_calls/external_call_indirect_4.sol` | unsupported: state variable shadowing across contracts |
| `smtCheckerTests/external_calls/external_call_indirect_5.sol` | unsupported: state variable shadowing across contracts |
| `smtCheckerTests/external_calls/external_call_semantic_this_1.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_semantic_this_2.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_semantic_this_3.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_array_struct_trusted_1.sol` | unsupported: struct constructors |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_array_struct_trusted_2.sol` | unsupported: struct constructors |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_array_trusted_1.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_array_trusted_2.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_struct_trusted_1.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_struct_trusted_2.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_struct_trusted_3.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_address_inside_struct_trusted_4.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_array_struct_trusted_1.sol` | unsupported: struct constructors |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_array_struct_trusted_2.sol` | unsupported: struct constructors |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_array_trusted_1.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_array_trusted_2.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_struct_trusted_1.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_struct_trusted_2.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_struct_trusted_3.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_state_var_contract_inside_struct_trusted_4.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_call_this_with_value_1.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_this_with_value_2.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_to_function_inherited_from_abstract_base.sol` | no-claim |
| `smtCheckerTests/external_calls/external_call_with_gas_1.sol` | no-claim |
| `smtCheckerTests/external_calls/external_call_with_value_1.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_with_value_2.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_call_with_value_3.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/external_hash.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/external_calls/external_hash_known_code_pure.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/external_calls/external_hash_known_code_pure_trusted.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy.sol` | unsupported: external calls outside `try` |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_2.sol` | unsupported: external calls outside `try` |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_2_trusted.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_3.sol` | unsupported: external calls outside `try` |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_indirect.sol` | no-claim |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_indirect_trusted.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_trusted.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_unsafe.sol` | no-claim |
| `smtCheckerTests/external_calls/external_hash_known_code_state_reentrancy_unsafe_trusted.sol` | unsupported: contract creation |
| `smtCheckerTests/external_calls/external_hash_known_code_state_trusted.sol` | no-claim |
| `smtCheckerTests/external_calls/external_hash_known_code_state_unsafe.sol` | no-claim |
| `smtCheckerTests/external_calls/external_hash_known_code_state_unsafe_trusted.sol` | no-claim |
| `smtCheckerTests/external_calls/external_inc.sol` | no-claim |
| `smtCheckerTests/external_calls/external_reentrancy_1.sol` | no-claim |
| `smtCheckerTests/external_calls/external_reentrancy_2.sol` | no-claim |
| `smtCheckerTests/external_calls/external_reentrancy_crypto.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/external_calls/external_single_inc.sol` | no-claim |
| `smtCheckerTests/external_calls/internal_library_external_call_1.sol` | no-claim |
| `smtCheckerTests/external_calls/internal_library_external_call_2.sol` | no-claim |
| `smtCheckerTests/external_calls/internal_library_external_call_3.sol` | no-claim |
| `smtCheckerTests/external_calls/mutex_f_no_guard.sol` | no-claim |
| `smtCheckerTests/external_calls/staticcall_mutex.sol` | unsupported: string literals |
| `smtCheckerTests/external_calls/staticcall_mutex_2.sol` | unsupported: string literals |
| `smtCheckerTests/external_calls/staticcall_reentrancy_view.sol` | unsupported: tuple from a non-call expression |
| `smtCheckerTests/external_calls/token_trusted_transfer_correct.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/token_trusted_transfer_wrong.sol` | unsupported: `this` |
| `smtCheckerTests/external_calls/underflow_only_in_external_call.sol` | no-claim |
| `smtCheckerTests/file_level/` | no-claim |
| `smtCheckerTests/file_level/constant_string_at_file_level.sol` | unsupported: string literals |
| `smtCheckerTests/file_level/constants_at_file_level_referencing.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/file_level/file_level_call_via_module.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/file_level/module_constants_1.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/file_level/module_constants_functions_1.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/file_level/overloads.sol` | unsupported: string literals |
| `smtCheckerTests/file_level/same_constants_different_files.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/function_selector/` | compiler-only |
| `smtCheckerTests/functions/abi_encode_functions.sol` | no-claim |
| `smtCheckerTests/functions/constructor_base_basic.sol` | no-claim |
| `smtCheckerTests/functions/constructor_hierarchy_diamond_2.sol` | duplicate of smtCheckerTests/functions/constructor_hierarchy_diamond.sol |
| `smtCheckerTests/functions/constructor_hierarchy_diamond_empty_middle.sol` | duplicate of smtCheckerTests/functions/constructor_hierarchy_empty_chain.sol |
| `smtCheckerTests/functions/constructor_hierarchy_diamond_empty_middle_empty_base.sol` | duplicate of smtCheckerTests/functions/constructor_hierarchy_empty_chain.sol |
| `smtCheckerTests/functions/constructor_hierarchy_empty_middle.sol` | duplicate of smtCheckerTests/functions/constructor_hierarchy_empty_chain.sol |
| `smtCheckerTests/functions/constructor_hierarchy_empty_middle_no_invocation.sol` | no-claim |
| `smtCheckerTests/functions/constructor_this.sol` | no-claim |
| `smtCheckerTests/functions/function_call_does_not_clear_local_vars.sol` | unsupported: `this` |
| `smtCheckerTests/functions/function_call_state_var_init.sol` | no-claim |
| `smtCheckerTests/functions/function_external_call_should_not_inline_1.sol` | no-claim |
| `smtCheckerTests/functions/function_external_call_should_not_inline_2.sol` | no-claim |
| `smtCheckerTests/functions/function_inside_branch_modify_state_var_3.sol` | no-claim |
| `smtCheckerTests/functions/functions_attached_1_fail.sol` | no-claim |
| `smtCheckerTests/functions/functions_external_1.sol` | unsupported: external calls outside `try` |
| `smtCheckerTests/functions/functions_external_2.sol` | unsupported: external calls outside `try` |
| `smtCheckerTests/functions/functions_external_3.sol` | unsupported: external calls outside `try` |
| `smtCheckerTests/functions/functions_external_4.sol` | no-claim |
| `smtCheckerTests/functions/functions_identifier_nested_tuple_2.sol` | unsupported: nested or parenthesized tuples |
| `smtCheckerTests/functions/functions_identifier_nested_tuple_3.sol` | no-claim |
| `smtCheckerTests/functions/functions_identity_1_fail.sol` | no-claim |
| `smtCheckerTests/functions/functions_identity_2_fail.sol` | no-claim |
| `smtCheckerTests/functions/functions_identity_as_tuple_fail.sol` | no-claim |
| `smtCheckerTests/functions/functions_library_1_fail.sol` | no-claim |
| `smtCheckerTests/functions/functions_library_internal.sol` | no-claim |
| `smtCheckerTests/functions/functions_storage_var_1_fail.sol` | no-claim |
| `smtCheckerTests/functions/functions_storage_var_2_fail.sol` | no-claim |
| `smtCheckerTests/functions/functions_trivial_condition_for_only_call.sol` | no-claim |
| `smtCheckerTests/functions/functions_trivial_condition_if.sol` | no-claim |
| `smtCheckerTests/functions/functions_trivial_condition_require.sol` | no-claim |
| `smtCheckerTests/functions/functions_trivial_condition_while_only_call.sol` | no-claim |
| `smtCheckerTests/functions/internal_call_inheritance.sol` | no-claim |
| `smtCheckerTests/functions/internal_call_with_assertion_1_fail.sol` | no-claim |
| `smtCheckerTests/functions/internal_call_with_assertion_inheritance_1_fail.sol` | no-claim |
| `smtCheckerTests/functions/internal_multiple_calls_with_assertion_1_fail.sol` | no-claim |
| `smtCheckerTests/functions/library_constant_2.sol` | unsupported: libraries |
| `smtCheckerTests/functions/library_public_called_as_internal_1.sol` | no-claim |
| `smtCheckerTests/functions/library_public_called_as_internal_2.sol` | no-claim |
| `smtCheckerTests/functions/recursive_multi_return.sol` | no-claim |
| `smtCheckerTests/functions/recursive_multi_return_2.sol` | no-claim |
| `smtCheckerTests/functions/super_function_assert.sol` | unsupported: `super` |
| `smtCheckerTests/functions/this_external_call.sol` | unsupported: `this` |
| `smtCheckerTests/functions/this_external_call_2.sol` | unsupported: `this` |
| `smtCheckerTests/functions/this_external_call_return.sol` | unsupported: `this` |
| `smtCheckerTests/functions/this_external_call_sender.sol` | unsupported: `this` |
| `smtCheckerTests/functions/this_external_call_tx_origin.sol` | unsupported: `this` |
| `smtCheckerTests/functions/this_state.sol` | unsupported: `this` |
| `smtCheckerTests/functions/getters/` | unsupported: `this` |
| `smtCheckerTests/functions/getters/array_of_structs_1.sol` | no-claim |
| `smtCheckerTests/functions/getters/array_of_structs_2.sol` | unsupported: struct constructors |
| `smtCheckerTests/functions/getters/array_of_structs_3.sol` | unsupported: struct constructors |
| `smtCheckerTests/functions/getters/bytes.sol` | unsupported: string literals |
| `smtCheckerTests/functions/getters/external_getter_1.sol` | unsupported: contract creation |
| `smtCheckerTests/functions/getters/external_getter_2.sol` | unsupported: state variable shadowing across contracts |
| `smtCheckerTests/functions/getters/fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/functions/getters/function.sol` | no-claim |
| `smtCheckerTests/functions/getters/mapping_with_cast.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/functions/getters/static_array.sol` | unsupported: inline array literals |
| `smtCheckerTests/functions/getters/string.sol` | unsupported: string literals |
| `smtCheckerTests/functions/getters/struct_1.sol` | unsupported: tuple from a non-call expression |
| `smtCheckerTests/functions/getters/struct_3.sol` | unsupported: string literals |
| `smtCheckerTests/functions/getters/struct_4.sol` | unsupported: function types |
| `smtCheckerTests/functions/getters/struct_with_reassignment.sol` | unsupported: tuple from a non-call expression |
| `smtCheckerTests/imports/` | unsupported: multi-source files and imports |
| `smtCheckerTests/inheritance/` | no-claim |
| `smtCheckerTests/inheritance/base_contract_assertion_fail_3.sol` | unsupported: `super` |
| `smtCheckerTests/inheritance/base_contract_assertion_fail_4.sol` | unsupported: `super` |
| `smtCheckerTests/inheritance/base_contract_assertion_fail_5.sol` | unsupported: `super` |
| `smtCheckerTests/inheritance/base_contract_assertion_fail_6.sol` | unsupported: `super` |
| `smtCheckerTests/inheritance/diamond_super_1.sol` | unsupported: `super` |
| `smtCheckerTests/inheritance/diamond_super_2.sol` | unsupported: `super` |
| `smtCheckerTests/inheritance/diamond_super_3.sol` | unsupported: `super` |
| `smtCheckerTests/inline_assembly/` | unsupported: inline assembly |
| `smtCheckerTests/invariants/` | no-claim |
| `smtCheckerTests/loops/` | no-claim |
| `smtCheckerTests/loops/while_1_infinite.sol` | duplicate of smtCheckerTests/loops/while_1.sol |
| `smtCheckerTests/modifiers/` | no-claim |
| `smtCheckerTests/natspec/` | no-claim |
| `smtCheckerTests/operators/` | no-claim |
| `smtCheckerTests/operators/assignment_chain_tuple_contract_3.sol` | unsupported: shadowing a built-in |
| `smtCheckerTests/operators/assignment_module_contract_member_variable.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/operators/bitwise_and_fixed_bytes.sol` | unsupported: string literals |
| `smtCheckerTests/operators/bitwise_not_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/bitwise_or_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/bitwise_xor_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/bytes_new.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/compound_assignment_right_shift.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/operators/compound_bitwise_and_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/compound_bitwise_or_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/compound_bitwise_string_literal.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/compound_bitwise_string_literal_2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/compound_bitwise_string_literal_3.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/compound_bitwise_xor_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/function_call_named_arguments.sol` | unsupported: named arguments |
| `smtCheckerTests/operators/index_access_for_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/index_access_for_string.sol` | unsupported: string literals |
| `smtCheckerTests/operators/slice.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/slice_access.sol` | unsupported: calldata array slices |
| `smtCheckerTests/operators/slice_default_end.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/slice_default_start.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/operators/slices_3.sol` | unsupported: calldata array slices |
| `smtCheckerTests/operators/ternary_operator_with_tuple.sol` | solc-warning |
| `smtCheckerTests/operators/tuple_rationals_conditional.sol` | unsupported: tuple from a non-call expression |
| `smtCheckerTests/operators/shifts/shr_unused.sol` | unsupported: fixed-point types |
| `smtCheckerTests/operators/userDefined/user_defined_operations_on_constants.sol` | unsupported: user-defined operators |
| `smtCheckerTests/operators/userDefined/user_defined_operator_matches_equivalent_function_call.sol` | unsupported: user-defined operators |
| `smtCheckerTests/operators/userDefined/user_defined_overflow.sol` | unsupported: user-defined operators |
| `smtCheckerTests/options/engine_none.sol` | no-claim |
| `smtCheckerTests/out_of_bounds/` | no-claim |
| `smtCheckerTests/overflow/` | no-claim |
| `smtCheckerTests/simple/` | no-claim |
| `smtCheckerTests/special/abi_decode_memory_v2.sol` | no-claim |
| `smtCheckerTests/special/abi_decode_memory_v2_value_types.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/special/abi_decode_simple.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/special/abi_encode_slice.sol` | no-claim |
| `smtCheckerTests/special/blobhash_beyond_limit.sol` | unsupported: `blobhash` |
| `smtCheckerTests/special/block_vars_chc_internal.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/blockhash.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/chainid.sol` | no-claim |
| `smtCheckerTests/special/event.sol` | unsupported: events |
| `smtCheckerTests/special/gasleft.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/many.sol` | no-claim |
| `smtCheckerTests/special/many_internal.sol` | no-claim |
| `smtCheckerTests/special/msg_data.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/msg_parens_1.sol` | solc-warning |
| `smtCheckerTests/special/msg_sender_3.sol` | unsupported: state variable shadowing across contracts |
| `smtCheckerTests/special/msg_sender_fail_1.sol` | duplicate of smtCheckerTests/special/msg_sender_1.sol |
| `smtCheckerTests/special/msg_sig.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/msg_value_2.sol` | no-claim |
| `smtCheckerTests/special/msg_value_inheritance_1.sol` | duplicate of smtCheckerTests/special/msg_value_4.sol |
| `smtCheckerTests/special/msg_value_inheritance_2.sol` | no-claim |
| `smtCheckerTests/special/msg_value_inheritance_3.sol` | duplicate of smtCheckerTests/special/range_check.sol |
| `smtCheckerTests/special/prevrandao.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/this.sol` | no-claim |
| `smtCheckerTests/special/this_state.sol` | unsupported: `this` |
| `smtCheckerTests/special/timestamp.sol` | no-claim |
| `smtCheckerTests/special/timestamp_2.sol` | no-claim |
| `smtCheckerTests/special/tx_data_gasleft_changes.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/tx_data_immutable.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/special/tx_data_immutable_fail.sol` | no-claim |
| `smtCheckerTests/special/tx_vars_chc_internal.sol` | unsupported: `block`/`tx`/`gasleft`/`msg.data` |
| `smtCheckerTests/special/tx_vars_reentrancy_1.sol` | no-claim |
| `smtCheckerTests/special/tx_vars_reentrancy_2.sol` | no-claim |
| `smtCheckerTests/try_catch/try_call_in_catch_1.sol` | no-claim |
| `smtCheckerTests/try_catch/try_call_in_catch_2.sol` | no-claim |
| `smtCheckerTests/try_catch/try_inside_if.sol` | no-claim |
| `smtCheckerTests/try_catch/try_inside_while.sol` | no-claim |
| `smtCheckerTests/try_catch/try_multiple_returned_values_with_tuple.sol` | unsupported: `this` |
| `smtCheckerTests/try_catch/try_nested_3.sol` | unsupported: `this` |
| `smtCheckerTests/try_catch/try_new.sol` | no-claim |
| `smtCheckerTests/try_catch/try_public_var.sol` | unsupported: `this` |
| `smtCheckerTests/try_catch/try_public_var_mapping.sol` | unsupported: `this` |
| `smtCheckerTests/try_catch/try_string_literal_to_bytes_array.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/try_catch/try_string_literal_to_fixed_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/bytes_to_fixed_bytes_1.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/bytes_to_fixed_bytes_1_fail.sol` | no-claim |
| `smtCheckerTests/typecast/cast_different_size_1.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/cast_larger_2_fail.sol` | no-claim |
| `smtCheckerTests/typecast/cast_larger_3.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/cast_smaller_3.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/fixed_bytes_array_from_strig_inline_array.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/function_type_to_function_type_external.sol` | no-claim |
| `smtCheckerTests/typecast/function_type_to_function_type_internal.sol` | no-claim |
| `smtCheckerTests/typecast/implicit_cast_string_literal_byte.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/slice_to_bytes.sol` | no-claim |
| `smtCheckerTests/typecast/slice_to_fixed_bytes_1.sol` | no-claim |
| `smtCheckerTests/typecast/string_literal_to_dynamic_bytes.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_constant_initialization_1.sol` | no-claim |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_constant_initialization_2.sol` | unsupported: string literals |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_constructor_for_deployment.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_explicit.sol` | no-claim |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_function_call.sol` | no-claim |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_modifier.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_return.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_return_multi.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/typecast/string_literal_to_fixed_bytes_upcast.sol` | unsupported: string literals |
| `smtCheckerTests/typecast/string_to_bytes_push_1.sol` | unsupported: string literals |
| `smtCheckerTests/typecast/string_to_bytes_push_2.sol` | unsupported: string literals |
| `smtCheckerTests/types/` | no-claim |
| `smtCheckerTests/types/address_call.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/address_staticcall.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/address_transfer_3.sol` | unsupported: `this` |
| `smtCheckerTests/types/array_aliasing_memory_1.sol` | unsupported: array parameters of public functions |
| `smtCheckerTests/types/array_aliasing_memory_2.sol` | unsupported: array parameters of public functions |
| `smtCheckerTests/types/array_literal_1.sol` | unsupported: string literals |
| `smtCheckerTests/types/array_literal_2.sol` | unsupported: string literals |
| `smtCheckerTests/types/array_literal_3.sol` | unsupported: string literals |
| `smtCheckerTests/types/array_literal_4.sol` | unsupported: string literals |
| `smtCheckerTests/types/array_literal_5.sol` | unsupported: string literals |
| `smtCheckerTests/types/array_literal_6.sol` | unsupported: string literals |
| `smtCheckerTests/types/array_literal_7.sol` | unsupported: string literals |
| `smtCheckerTests/types/array_static_aliasing_memory_5.sol` | unsupported: array parameters of public functions |
| `smtCheckerTests/types/bytes_length.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/contract_3.sol` | solc-warning |
| `smtCheckerTests/types/contract_address_conversion_2.sol` | solc-warning |
| `smtCheckerTests/types/fixed_bytes_2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/fixed_bytes_access_4.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/fixed_bytes_access_5.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/fixed_bytes_access_6.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/fixed_bytes_range.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/function_type_arrays.sol` | unsupported: function types |
| `smtCheckerTests/types/function_type_external_address.sol` | unsupported: function types |
| `smtCheckerTests/types/mapping_equal_keys_2.sol` | duplicate of smtCheckerTests/types/mapping_equal_keys_1.sol |
| `smtCheckerTests/types/mapping_unsupported_key_type_1.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/static_array_length_1.sol` | duplicate of smtCheckerTests/types/static_array_length_3.sol |
| `smtCheckerTests/types/string_length.sol` | unsupported: string literals |
| `smtCheckerTests/types/string_literal_assignment_1.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/string_literal_assignment_2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/string_literal_assignment_3.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/string_literal_assignment_4.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/string_literal_assignment_5.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/string_literal_comparison_1.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/types/struct_1.sol` | unsupported: struct constructors |
| `smtCheckerTests/types/tuple_different_count_assignment_1.sol` | unsupported: tuple from a non-call expression |
| `smtCheckerTests/types/tuple_different_count_assignment_2.sol` | unsupported: nested or parenthesized tuples |
| `smtCheckerTests/types/tuple_extra_parens_7.sol` | unsupported: string literals |
| `smtCheckerTests/types/tuple_return_branch.sol` | unsupported: struct constructors |
| `smtCheckerTests/types/type_interfaceid.sol` | unsupported: `type(C)` members |
| `smtCheckerTests/types/struct/struct_constructor_fixed_bytes_from_string_1.sol` | unsupported: string literals |
| `smtCheckerTests/types/struct/struct_constructor_named_args.sol` | unsupported: named arguments |
| `smtCheckerTests/types/struct/struct_constructor_named_args_2.sol` | unsupported: named arguments |
| `smtCheckerTests/types/struct/struct_external_function_pointer.sol` | unsupported: function types |
| `smtCheckerTests/types/struct/struct_nested_constructor.sol` | unsupported: struct constructors |
| `smtCheckerTests/types/struct/struct_nested_constructor_named_args.sol` | unsupported: named arguments |
| `smtCheckerTests/types/struct/struct_nested_temporary.sol` | unsupported: struct constructors |
| `smtCheckerTests/types/struct/struct_state_constructor.sol` | unsupported: struct constructors |
| `smtCheckerTests/types/struct/struct_temporary.sol` | unsupported: struct constructors |
| `smtCheckerTests/unchecked/` | no-claim |
| `smtCheckerTests/unchecked/block_inside_unchecked.sol` | duplicate of semanticTests/arithmetics/block_inside_unchecked.sol |
| `smtCheckerTests/unsupported/assembly_1.sol` | no-claim |
| `smtCheckerTests/userTypes/conversion_1.sol` | duplicate of semanticTests/userDefinedValueType/conversion.sol |
| `smtCheckerTests/userTypes/conversion_2.sol` | duplicate of semanticTests/userDefinedValueType/conversion.sol |
| `smtCheckerTests/userTypes/conversion_3.sol` | duplicate of semanticTests/userDefinedValueType/conversion.sol |
| `smtCheckerTests/userTypes/conversion_4.sol` | duplicate of semanticTests/userDefinedValueType/conversion.sol |
| `smtCheckerTests/userTypes/fixedpoint.sol` | solc-warning |
| `smtCheckerTests/userTypes/in_parenthesis_2.sol` | unsupported: type conversion in this position |
| `smtCheckerTests/userTypes/multisource.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/userTypes/multisource_module.sol` | unsupported: multi-source files and imports |
| `smtCheckerTests/userTypes/user_abi_1.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/userTypes/user_abi_2.sol` | unsupported: `bytes`, `bytesN` and `string` types |
| `smtCheckerTests/userTypes/user_type_as_array_elem_1.sol` | no-claim |
| `smtCheckerTests/userTypes/user_type_as_array_elem_2.sol` | no-claim |
| `smtCheckerTests/userTypes/user_type_as_library_constant_2.sol` | no-claim |
| `smtCheckerTests/userTypes/user_type_as_struct_member_1.sol` | unsupported: struct constructors |
| `smtCheckerTests/userTypes/user_type_over_fixed_bytes_can_be_initialized_from_string_literal.sol` | unsupported: string literals |
| `smtCheckerTests/verification_target/` | no-claim |
| `smtCheckerTests/verification_target/simple_assert_with_require_message.sol` | unsupported: string literals |
