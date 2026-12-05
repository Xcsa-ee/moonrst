Tables
======

Grid table
----------

+-------+-------+
| a     | b     |
+=======+=======+
| 1     | 2     |
+-------+-------+

Grid with span
--------------

+----------+----------+
| spanning            |
+----------+----------+
| left     | right    |
+----------+----------+

Simple table
------------

=====  =====
col 1  col 2
=====  =====
a      b
c      d
=====  =====

CSV table
---------

.. csv-table:: Sample
   :header: "name", "value"

   "x", "1"
   "y", "2"

List table
----------

.. list-table:: Items
   :header-rows: 1

   * - name
     - value
   * - p
     - 3