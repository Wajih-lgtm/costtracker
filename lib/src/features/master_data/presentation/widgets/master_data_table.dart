
import 'package:flutter/material.dart';

class MasterDataTableSource extends DataTableSource {
  final List<DataRow> data;

  MasterDataTableSource({required this.data});

  @override
  DataRow? getRow(int index) {
    return data[index];
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => data.length;

  @override
  int get selectedRowCount => 0;
}

class MasterDataTable extends StatefulWidget {
  final List<DataColumn> columns;
  final List<DataRow> rows;

  const MasterDataTable({
    super.key,
    required this.columns,
    required this.rows,
  });

  @override
  State<MasterDataTable> createState() => _MasterDataTableState();
}

class _MasterDataTableState extends State<MasterDataTable> {
  int _rowsPerPage = 10;
  int _sortColumnIndex = 0;
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    final MasterDataTableSource source = MasterDataTableSource(data: widget.rows);
    return PaginatedDataTable(
      header: const Text('Master Data'),
      columns: widget.columns,
      source: source,
      rowsPerPage: _rowsPerPage,
      onRowsPerPageChanged: (int? value) {
        setState(() {
          _rowsPerPage = value!;
        });
      },
      sortColumnIndex: _sortColumnIndex,
      sortAscending: _sortAscending,
    );
  }
}
