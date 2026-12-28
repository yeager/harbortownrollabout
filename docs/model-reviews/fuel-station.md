# Harbor Fuel station

[Before and after by day and night](../verification/fuel-shop.jpg). The rows show the forecourt, pump approach, shop front, interior inspection, view through the window and rear wall. The interior camera is for inspection only. The public door remains fixed. A seventh camera inside the canopy was discarded.

The [canopy study and street photographs](station-canopy.md) informed the colored fascia, pale soffit and lighting. The [shopfront references](station-front-20261219.md) informed the dark aluminum window profiles. The site reads clearly at road distance. At the pumps the cabinets, hoses, grade colors and prices give useful scale. The shop has a plain rear wall, an abrupt roof edge and little visible interior furnishing beyond the left-hand shelving. The large posters obscure most of the view toward the checkout. The detached wash hall has a separate review.

Shape 65, detail 65, color 70, material 55, design fidelity 50, game fit 70. Provisional **50/100**. Rear service access, perimeter detailing, seasonal appearance and close inspection of individual pump hardware remain open.

## Grocery bays

The [Shopfitting Warehouse assembly guide](https://www.shopfittingwarehouse.co.uk/pages/retail-wall-shelving-assembly-guide) informed the uprights, bases and shelf layout. The former six unsupported shelves stopped 215 mm short of the rear wall. The left shelf extended 55 mm into the side wall. The two new freestanding bays have four tiers each and 56 cartons with three heights and blank label bands. Their dark shelf edges and plinths separate the stock from the pale floor and wall. The first two window posters move toward opposite edges to reveal the stock. All three clear the transoms. The doughnut icon uses 32 by 8 segments.

Shape 65, detail 60, color 65, material 55, reference fidelity 60 and game fit 65. Provisional **55/100**. The labels lack product artwork. The cases have square edges and use a shared matte finish. The stock is culled beyond a nominal 24 m with a 2 m margin.

## Rendering checks

Linux Godot NG 26443087b Compatibility, eight llvmpipe workers at 960 × 760. The sheet shows the supported shelving with shadows enabled. The final interior batch receives lighting but skips casting shadows. Matched day and night exterior window captures before and after that change had zero RGB difference. The interior itself is sealed. The original dispenser instancing experiment remains off.

The original 48 shelf and carton boxes used 576 triangles. The revised 134 instances use 1,608 triangles in one submission. A single merged mesh with simplified labels and a full back panel was slower in isolated tests. The revised open shelves also cost more in isolated close-ups. The earlier full-city run with shelf shadows enabled took 42.80 versus 41.45 ms at the nearest daylight window.

A separate full-city run alternated the original shelf layout and the final one behind the revised posters. ABBA BAAB order, four settling and twelve timed frames per block. Mean ms/frame changed from 40.70 to 40.87 at the daylight window, 40.21 to 40.33 from the forecourt, 41.97 to 41.90 at the night window and 36.05 to 36.51 from the night forecourt. The cost was mixed despite fewer submissions. There is no measured frame rate gain here.

Draw calls fell by 143 at the closest daylight window and by 95 in the other three views. The graphical pump price test checked the floor, posts, shelf contacts, all 56 carton bases, eight displays and 24 nozzle prices across seven locales. The pump trip, world signs, city perimeter and building occlusion tests passed.
