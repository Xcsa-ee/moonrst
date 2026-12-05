Inline markup
=============

Emphasis *em*, strong **strong**, literal ``lit``, title `ref`,
role :code:`inline code`, math :math:`a^2+b^2`, sub H\ :sub:`2`\ O,
sup E=MC\ :sup:`2`, abbrev :abbreviation:`HTML (HyperText)`.

Escaped \*star\* and protected space should survive.

An external link to `MoonBit <https://www.moonbitlang.com>`_ here.

A named internal target:

.. _internal-target:

Paragraph with target id.

Reference to internal-target_.

Substitution test: |logo| and |txt|.

.. |logo| image:: logo.png
   :alt: LOGO

.. |txt| replace:: **bold** text

Footnote markers: [#f1]_ and [*]_ and [CIT2002]_.

.. [#f1] First footnote.

.. [*] Symbol footnote.

.. [CIT2002] A citation body.