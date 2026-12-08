# Harbor Town Rollabout

![Harbor Town Rollabout](branding/rollabout-en.png)

Choose Axel or Alma and explore a waterfront neighbourhood inspired by Hammarby Sjöstad in Stockholm. Drive a bus, collect the bins or leave your vehicle at the quay and take the ferry. You can follow a job or just see where the road goes.

## What's new in v0.1.10

- Pick up and deliver roll-off containers in the new container truck. Use the phone to repeat the job.
- Explore the improved city bus interior and use the emergency doctor's car in the city.
- Find vehicles more easily in the expanded fleet parking area and use the wider drive-through at Dax.
- Road traffic lights have more compact 200 mm signal heads and sit at the standard Swedish mounting height. Tram signals and amber crossing warnings remain separate.

See the [GitHub release notes](https://github.com/yeager/harbortownrollabout/releases/tag/v0.1.10) for the full overview and package checksums.

## Container truck

Choose **Container truck** under **Work vehicles**. Open the in-game phone and choose **Take a container job**. Follow the arrows and stop in the marked bay. Select **Load container**, then drive to the delivery bay and select **Unload container**. The truck lines itself up within the bay and works the hooklift. The delivery earns 15 points and 15 coins, and you can accept a new job on the phone. If you quit during loading or unloading, **Continue** takes you back to the start of that operation with the container in its previous position.

## Download and play

Choose the download for your computer. During startup, the bar below the logo follows the game as it loads and builds the town. The line above it shows the current step and an estimate of the time remaining.

| Platform | Download | Launch |
| --- | --- | --- |
| Windows (x64) | [Windows installer](https://github.com/yeager/harbortownrollabout/releases/download/v0.1.10/harbortown-0.1.10-windows-x64.exe) | Run the installer, choose your language, then open **harbortown** from the Start menu. |
| Mac with Apple Silicon (M-series) | [Apple Silicon DMG](https://github.com/yeager/harbortownrollabout/releases/download/v0.1.10/harbortown-0.1.10-macOS-arm64.dmg) | Open the disk image and drag **harbortown** into **Applications**. |
| Mac with an Intel processor | [Intel Mac DMG](https://github.com/yeager/harbortownrollabout/releases/download/v0.1.10/harbortown-0.1.10-macOS-x86_64.dmg) | Open the disk image and drag **harbortown** into **Applications**. |
| Ubuntu or Debian (Intel or AMD, 64-bit) | [DEB package](https://github.com/yeager/harbortownrollabout/releases/download/v0.1.10/harbortown-0.1.10-x86_64.deb) | Install the package, then open **harbortown** from your apps. |
| Fedora (Intel or AMD, 64-bit) | [RPM package](https://github.com/yeager/harbortownrollabout/releases/download/v0.1.10/harbortown-0.1.10-x86_64.rpm) | Install the package, then open **harbortown** from your apps. |
| Linux x86-64 and Steam Deck | [Linux tar.gz](https://github.com/yeager/harbortownrollabout/releases/download/v0.1.10/harbortown-0.1.10-linux-x86_64.tar.gz) | Extract the archive, then run `./harbortown` from that folder. |

On a Mac, open **Apple menu → About This Mac** if you’re unsure which download to choose. If you see an M-series chip, choose Apple Silicon. These are preview builds. The Windows installer and both Mac downloads pass an automated start check on their respective systems.

On Fedora, the RPM pulls in DejaVu Sans for the shop signs. If you use the portable archive on a minimal Fedora installation, install the `dejavu-sans-fonts` package first.

### Steam Deck

Choose **Linux tar.gz** from the table above. In Desktop Mode, extract it into your home folder and keep `harbortown` and `harbortown.pck` together. To launch from Gaming Mode, use **Add a Non-Steam Game** in the desktop Steam client and select the `harbortown` executable. The game runs natively on SteamOS. While playing, press the **☰** menu button to pause, then press **left** on the D-pad to move from **Resume** to **Settings**, then press **A**. Use **L1/R1** to switch tabs. The driving hints use **R2** for gas and **L2** for braking on Steam Deck.

The game defaults to **Compatibility (OpenGL)**. If streets or objects turn light blue while using another graphics mode, select **Compatibility (OpenGL)** under **Settings → Graphics** and restart the game. In Swedish, the option is **Inställningar → Grafik → Kompatibilitet (OpenGL)**.

Under **Settings → Graphics**, change the 3D resolution, MSAA, texture filtering, frame rate limit, V-Sync, sun shadows and light glow while the game is running. Lowering the 3D resolution keeps the menus and text at their normal resolution. Forward+ and Mobile also offer post-process antialiasing. Forward+ adds contact shadows and offers TAA when temporal upscaling is off. **Reset graphics details** restores the rendering mode’s defaults. Changing the rendering mode still requires a restart.

If preview **v0.1.3-ci.10** closes before the menu appears on Steam Deck, create an `override.cfg` file in the folder with `harbortown` and `harbortown.pck`. Add these settings and start the game again.

```ini
[rendering]
anti_aliasing/quality/msaa_3d=0
```

If the file already exists, put the setting in its existing `[rendering]` section and preserve the other settings.

In the Teslo Sybertrak, press **C** to switch to the driver's view. The center screen shows your speed and switches to the rear camera while you reverse.

## Gamepad

Connect a gamepad recognized by your system. Use the **D-pad** and the **bottom face button** (A on Xbox, Cross on PlayStation) to navigate and confirm in menus. Use the **left stick** to walk or steer and the **right stick** to adjust the camera. In a vehicle, the **right trigger** accelerates and the **left trigger** brakes. Release the left trigger after stopping, then press it again to reverse a road vehicle.

The **left face button** (X / Square) enters or exits a vehicle, the **top face button** (Y / Triangle) switches camera view, and the **right shoulder button** sounds the horn. On foot, press the **right face button** (B / Circle) to jump or the **bottom face button** for the current mission action. While driving, **B / Circle** toggles the siren or engine sound, and the **left shoulder button** toggles emergency lights on equipped vehicles. **Start / Options** pauses or resumes. **Back / Share** opens or closes the phone. If you get stuck, open the phone and select **Return to a safe place**. Click the **left stick** to unfold or put away the scooter, and click the **right stick** to open the town map in free drive. Close it with B / Circle or by clicking the right stick again. Holding the **left shoulder button** while walking forward makes the character run. On the scooter, push the left stick forward to accelerate or pull it back to brake. The amount of tilt controls the response.

Open **Settings → Gamepad** to adjust the dead zones for the left stick, right stick and triggers independently, camera speed and horizontal or vertical camera inversion. Use **Reset gamepad settings** to restore the defaults. In Settings, use the **shoulder buttons** to switch tabs and the **D-pad** to change sliders.

If the controller you are using disconnects during play, the game pauses and closes the in-game phone if it is open. Reconnect it or press **P** on the keyboard to resume. If you hold the right stick while resuming or closing the phone, centre it to regain camera control.

In the excavator, hold the **left shoulder button** to control the arm. Move the **right stick** sideways to turn the cab and vertically to raise or lower the boom. Move the **left stick** vertically to move the outer arm and sideways to tilt the bucket. Release the shoulder button to return to track and camera controls. Release and press the trigger again if you held it while operating the arm.

On the motorboat, squeeze the triggers lightly to manoeuvre at low speed. On the tram, use the right trigger for gradual acceleration and the left trigger for gradual braking.

## Tablet controls

Tap **Pause**, then **Settings** to open the game's options. Close Settings and tap **Resume** to continue. On Android tablets, the system **Back** control closes an open map, settings dialog or in-game phone. It closes an open receipt or the receipt list before closing the phone. During play, it can also pause or resume the game. If you switch away from the app during a trip, the game saves your progress and stays paused when you return.

Use the on-screen arrows to walk or steer. Hold the narrow green accelerator pedal or the wide copper-coloured brake pedal at the bottom right. To reverse a road vehicle, brake to a stop, lift your finger, then press the brake pedal again. Swipe in the middle of the game view to look around. The **✓** button appears when you can interact with a mission target.

In the excavator, tap **Arm controls**. Swipe sideways to rotate the cab or vertically to raise and lower the boom. Use the arrows to tilt the bucket and the **+** and **−** buttons to move the outer arm. Tap **Drive controls** to return to driving. If you are holding a pedal when you switch, lift your finger and press it again to move.

In the farm tractor in winter, tap **Spreader on** to stop spreading grit and salt while you plough. Tap **Spreader off** to turn spreading back on.

At an ice cream stop, tap **✓**, then tap the pictures that match the customer’s order. If the order has two flavours, tap them in either order.

## Your first drive

The main menu opens on **Emergency vehicles**. Switch tabs to browse other vehicles and scroll within a tab to see more. Select the star on a vehicle to add it to the **★** tab.

Click a vehicle picture, choose Axel or Alma, then select **Free exploration**. If the vehicle starts with a job, select **Start driving**. Hold **W** to move, steer with **A** and **D**, and press **S** to brake. The arrow keys work too. If you prefer the mouse, hold the left button to drive and move the mouse sideways to steer. Hold the right button to brake. To reverse, stop, release the right button, then hold it again. **R** brings you back to a safe spot if you get stuck. Traffic moves aside when it has room to avoid a collision. With collisions enabled, a strong hit can knock down traffic signals, street signs and lamps. Signs and lamps stay down when you resume the trip. Starting a new trip restores them. Hold **V** and move the mouse to look around. To use **F12** instead, turn on **Use F12 to look around** under **Settings → Driving**.

Choose **Practice driving** on the main menu to start in a marked driving-school car on a traffic-free course. Practise staying within 20 km/h, stopping at the STOP sign and waiting for green. If you get stuck there, **R** returns you to a safe spot on the course. Select **Return to town** when you’re ready to explore.

![The marked driving-school car on the practice course](examples/driving-school-car.jpg)

On snowy roads, a sharp turn above about 22 km/h can make a vehicle slide sideways and leave tyre marks. Ease off and straighten the wheel to regain grip. Ploughed lanes also give the tyres more grip. Drive the farm tractor forward in winter snow to plough and spread grit and salt. Other vehicles get extra grip on the treated strip. Use the **Spreader on/off** button to keep ploughing without spreading. To toggle the spreader with **7** on the main keyboard or number pad, enable the numbered vehicle shortcuts under **Settings → Driving**.

At a traffic light, stop on red, slow down on orange and go on green. By default, the game helps you stop at the line. If you enable **Allow driving through red lights** in Driving settings, crossing on red brings up a reminder. If a police car is nearby, it stops you at the line for up to three seconds or until the light turns green. If you stay stopped after the light turns green, cars queued directly behind you may honk until you move.

Turn indicators come on automatically as you steer. Look for blue **P** signs on Station Avenue, Norra kajgatan and Södra kajgatan, then park parallel to the kerb with the whole vehicle inside a white box.

The A-tractor tops out at 30 km/h. Cars may honk if they get stuck behind it.

Wait before a junction if there’s a queue on the other side. When you drive an ambulance, police car or fire engine with its blue lights or siren on, traffic gives way where there’s room. You can proceed on red once the crossing is clear.

![Choosing a vehicle on the main menu](docs/screenshots/vehicle-selection.png)

**Gentle driving** keeps most vehicles at or below 30 km/h. The Porsje GT5RS and Merseda SLS also use the 30 km/h limit during parcel jobs. With it on, you can complete a pickup or delivery by stopping at the marker. Open the phone with **T** to read where to go next.

## Things to try

- **Harvest barley at Kornvik.** Follow the farm lane southwest of the monster truck track. Walk up to the Claars Trionn 530 and use the usual enter-vehicle control. Drive the cutter through 12 sections of barley, then cross the grain grate beside the brewery loading bay to earn 15 coins. Leave the cab with the same control.

- **Stop at Dax.** Select Dax on the town map and follow the drive-through arrows. Stop at the speaker to order, then drive around to the pickup window. Use the on-screen order and pickup buttons or press the bottom face button on your controller. A burger costs eight coins, paid at pickup.

- **Bring a patient to the hospital.** Take an ambulance assignment and collect the patient at the square. Follow the arrows to the covered ambulance bay on East Avenue, drive inside and stop. The drop-off receipt appears on your phone. Look up to see the air ambulance land on the roof.
- **Drive the ladder truck.** Choose **Ladder truck** under **Emergency vehicles** to start in bay 01 at the fire station. You can also walk to the parked truck and enter it from beside the cab. The rear camera appears on the right while you reverse and hides when you stop. Use the blue-light control to switch the roof lamps on or off. In the game, traffic gives way to the ladder truck when its blue lights are on and there is room to move over.
- **Drive bus 74 to Sickla udde.** Pick up your first passengers at the square and drop them off at the school. The display inside the bus shows the next stop.
- **Take the garbage truck on its rounds.** Empty the bins at the square and the clinic, then unload at the marina. A full truck takes longer to get moving. Each villa has bins for paper, plastic and glass. Stop with the back of the truck near the bin you want to empty and use the help control.
- **Get a job while exploring.** After three minutes of driving in free roam without an active job or map destination, the phone rings if a job is available for your vehicle. Open the phone and choose **Take a job** to accept it. Time spent stopped or paused does not count. Collecting a star restarts the timer.
- **Haul gravel in the tipper truck.** Choose **Equipment yard** on the town map to find the excavator. Use it to dig from the pile and empty a bucket onto the loading deck. Switch to the tipper truck under **Work vehicles** and choose **Take a job** on the phone. Stop at each marked point and use the help control to collect the gravel and tip it for 15 coins.
- **Dig gravel as a job.** Choose the tracked excavator under **Work vehicles** and select **Take a job** on the phone. Scoop gravel from the pile and empty the bucket onto the loading deck for 10 coins. The tipper can collect the same gravel in a separate job.
- **Visit the construction site.** Choose **Construction site** on the town map in the western district. Watch the concrete mixer reverse up to the first house and pour into the formwork.
- **Race a monster truck.** Choose **Monster Truck** from the vehicle menu to start at the dirt track west of town. You can also find **Monster truck track** on the map and board the parked truck. Stop by the starting gantry and press **Space**, controller **A** or tablet **✓**. After the countdown, drive through all twelve markers in order. Finish ahead of the blue truck to win 35 coins.
- **Use the mobile crane.** Go to the mobile crane sign at the construction site on foot and press **Space** (controller **A**, tablet **✓**). Use **Left/Right** to swing and **Up/Down** to raise or lower the hook. Lower the hook over the beam and press **Space** to attach it. Raise the beam, swing it to the other marked pad, lower it, then press **Space** again to release it and earn 15 coins. Press **C** (controller **Y**, tablet camera button) to switch between the overview and the operator’s view, which follows the hook. Press **F** (controller **X**) to leave. Choose **Resume** after restarting the game to continue an active lift from the saved hook position.
- **Lay a new road.** Choose **Asphalt paver** in the vehicle menu. Drive straight down the gravel lane to lay 25 metres of asphalt, then drive past the cones to clear the way. The large roller compacts the middle and the small tandem roller finishes the edges. The finished road earns 20 coins. Press C to switch between the driver view and the exterior camera.
- **Drive the road milling machine.** Choose **Road milling machine** under **Work vehicles** in the vehicle menu. Free driving starts at the southern work vehicle yard. Drive straight ahead from the parking bay between the yellow lines to mill the eight-metre test lane. Completing the cut earns 15 coins and adds a receipt to the phone. After the truck pulls clear, park the mill off the lane and drive the asphalt paver along the same strip from west to east. Move the paver off the strip to let the roller compact the asphalt.
- **Drive the road marking truck.** Choose **Road marking truck** under **Work vehicles**. The truck starts at the southern work vehicle yard. Once the roller has backed away from the test strip, follow the dashed turquoise guide east to keep the spray nozzle just inside the asphalt edge. Press C to switch between the driver view and the exterior camera. On the paved area east of the yard, drive from west to east along the turquoise guide to paint five crossing stripes in a single pass and earn 15 coins. The parallel guide closer to the city wall marks the centerline pass. Follow it east to paint four separated dashes and earn another 15 coins. At the east end of the asphalt area, follow each of the four short turquoise guides from east to west. The four dividers mark three parking bays and earn another 15 coins. The driving view shows how much of the current stage is painted, and the next task appears in the driving view and phone as soon as the stage is complete.
- **Drive the vacuum truck.** Choose **Vacuum truck** under **Work vehicles** to start at the southern work vehicle yard. Press C to switch to the driver view. Drive straight ahead from its bay and stop at the yellow line with the rear hose over the flooded drain. Press Space or choose Empty the drain in the phone to lower the hose and drain the water. The status line shows when the hose is in place and the progress bar shows how much of the cycle remains. A full clearance earns 15 coins. Heavy rain can flood the drain again and start another job. Sustained heavy rain also floods a second drain, in the service bay beside the tram junction west of the work yard. Follow the new marker, face east and back up until the hose is above the grate.
- **Drive the concrete pump truck.** Choose **Concrete pump truck** under **Work vehicles** to start at the southern work vehicle yard with the boom folded and the stabilizers retracted. Press C to switch between the driver view and the exterior camera. To practise with the boom, stop in its own bay facing the same way as at the start. Press Space to deploy the stabilizers and unfold the boom. Once it is open, Q/E swing the boom and I/K, Y/G, O/L and the up/down arrows adjust the four joints. Press Space again to fold the boom and retract the stabilizers before driving. For the pour, reverse through the western entrance of the construction site and stop on the marked pump bay facing the avenue. In Gentle driving, press Space once at the construction site. The boom aims at the form and the mixer feeds the pump automatically. In manual mode, aim the hose over the square form with the boom controls. Completing the pour earns 20 coins.
- **Drive the bucket truck.** Choose **Bucket truck** under **Work vehicles**. Press **C** to switch between the driver view and the exterior camera. In the driver view, hold **V** and look toward a main mirror to see behind the truck. Use the activity in the phone to get a job, then follow the marker. Stop near it before raising the basket. Use the activity again to finish the job and lower the basket before driving.
- **Drive the timber truck.** Choose **Timber truck** under **Work vehicles** to start with a load of logs at the southern work vehicle yard. Press C to switch between the driver view and the exterior camera. To practise with the crane, stop in the truck’s own bay facing the same way as at the start. Press Space to deploy the stabilizers, then use Q/E to swing, I/K for the main boom, Y/G for the knuckle and O/L to open or close the grapple. Press Space again to fold the crane before driving. In Gentle driving, deploying the crane at its bay also loads the spare log. Moving a crane control gives you manual control. To load by hand, grip the log from the left cradle and release it in the gap in the top row. Fold the crane and follow the sawmill marker west along the southern avenue. Stop in the striped receiving bay and press Space to hand over the load for 20 coins.
- **Drive the street sweeper.** Choose **Street sweeper** under **Work vehicles** to start at the southern work vehicle yard. Press C for the driver view. Drive forward over fallen leaves so the two front brushes can collect them. Follow the row of leaves straight ahead from the parking bay. The marker moves to the next uncleared pile, and the status line counts the piles you have already swept. Clearing all twelve patches earns 15 coins.
- **Drive the snow blower.** Choose **Snow blower** under **Work vehicles** to start at the southern work vehicle yard. Press C to switch to the driver view. Drive straight ahead between the yellow stripes to clear the six-metre practice lane and earn 15 coins. The status line shows the percentage cleared, and a saved game remembers which parts you cleared. The lane has practice snow in every season. Press Space to switch the discharge between sides.
- **Collect concrete.** Choose **Concrete mixer** in the vehicle menu or find **Concrete plant** on the map. Stop straight under the loading chute and wait for the drum to fill. Follow the new marker to the construction site after loading. Stop straight in the marked bay to unload and receive a delivery receipt. A progress bar tells you how long to stay stopped while loading or unloading.
- **Visit the warehouse.** Choose **Warehouse** on the town map to see forklifts, pallet racks and a roller conveyor. From the middle aisle beside the yellow forklift, press **Space** (controller **A**) when the job prompt appears. Drive the forklift straight with **Up/Down**, raise or lower the forks with **Right/Left**, and press **Space** to pick up or set down a pallet. On controller, use the left stick and **A**. On a tablet, use the arrow pads and tap **✓** to start or transfer a pallet. Move three pallets to earn 15 coins. Press **F** (controller **X**) to leave. The loading prompt is farther inside the hall. Walk toward the loading door along the middle aisle for the unloading prompt. Choose **Resume** after restarting the game to continue from the forklift with your pallet progress intact.
- **Drive the bulldozer.** Choose **Bulldozer** under **Work vehicles** to start at the construction site. Steer while stopped to turn the tracks in opposite directions and pivot in place.
- **Reversing warning.** Work vehicles, ambulances and fire engines give a repeating double beep when moving backwards. At the construction site, the concrete mixer also gives this warning as it backs towards the formwork.
- **Return the ice cream crates.** In **Free exploration**, stop the ice cream van outside the kiosk on Station Avenue to collect two empty crates. Drive west along the same street and park in the bay marked **Ice cream depot**.
- **Change tyres at the garage.** Select **Fuel and tyre service** on the town map, stop beside the **Tyre service** sign and choose which tyres to fit. Summer tyres slide more and take longer to stop on snow. The game remembers the tyres fitted to each vehicle.
- **Repaint your car.** On the town map, choose **Sjöstaden Garage** for the automatic door nearest Parkgatan on Verkstadsgatan, or **Paint workshop** for the open booth beside the tyre rack. Follow the yellow lines and select **Choose paint colour** once stopped. Both workshops share the same saved colour for each supported car. Pick **Original paint** to restore its factory finish. The tow bay beside the tyre rack repairs cars delivered in the recovery jobs.
- **Drive the Merseda SLS.** Choose it under **Cars**. The silver coupe shows its gullwing doors raised when parked and closes them when you get in. Press **C** to switch between the driver’s seat and the outside camera.
- **Drive the Foord Modell T.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the Lamborgini Aventaro.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the Porsje 911 Turbå ’86.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the Willis Jip.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the Bentli Continentale GT.** Choose it under **Cars** or get in at the depot visitor parking.
- **Drive the Adrio Matrex 670 SL.** Choose it under **Leisure vehicles** or get in next to the recovery truck at the depot.
- **Tow the Airstrim Globetour.** In **Leisure vehicles**, choose **Adrio Matrex with Airstrim Globetour**. The caravan starts coupled to the motorhome in the eastbound lane of Station Avenue.
- **Drive the Viarello Huntsman 350 Pro 4×4.** Choose it under **Leisure vehicles** or get on at the depot visitor parking.
- **Drive the Peterbild 379 with its semitrailer.** Choose it under **Work vehicles** to start in the eastbound lane of Station Avenue, or board it beside the warehouse. Take wider turns so the trailer has room to follow.
- **Drive the emergency doctor car from inside.** Select **Emergency doctor car** under **Emergency vehicles** and press **C** to switch between the driver view and the exterior camera. The instrument display and the windshield projection show your current speed.
- **Drive the Passaro from inside.** Press **C** to switch between the driver’s seat and the outside camera. **Continue** restores the saved view.
- **Drive the Sport Kvattro from inside.** Choose **Audo Sport Kvattro** under **Cars** and press **C** to switch between the left-hand driver’s seat and the outside camera.
- **Deliver parcels in the DAM pickup.** Choose the pickup under **Work vehicles**, open the phone with **T** and select **Take a job**. Pick up two parcels at the square and watch them ride in the bed. Deliver them to the health centre and marina. Open **Delivery receipts** on the phone to read either receipt again.
- **Make the morning flour run.** Choose the tow truck in **Free exploration** and set the clock to **Day and night**. Stop beside the square between 5 a.m. and noon to load three flour sacks. Stop outside the bakery opposite the fire station to unload them. Your delivery receipt is in the phone.
- **Bring a cake to a birthday party.** Walk up to the pink box at the bakery door and carry it to the party table in the square. The host opens the lid when you arrive.
- **Find the moon rabbit.** Look on the pavement outside the sweet shop. Carry the lost figurine to the counter in the clothing shop to hear the owner's thank-you.
- **Spend your first coins.** Park near Station Avenue, press **F** to get out, then walk to the pizzeria or sweet shop. Use **Tab** to choose what you want and **Enter** to buy it.
- **Visit the villa district.** Choose **Villa district** on the town map to find the houses beside the tram tracks on Workshop Street. The arrows lead into an empty driveway. Set the season to **Winter** and the time to **Night** to see the lights along the roofs, fences and garden trees.
- **Visit Glasgården.** Choose **Glasgården** on the town map. Walk through the entrance on Station Avenue to reach the hall and the two ground-floor shops.
- **Visit the shopping centre.** Choose **Shopping centre** on the town map and park by the pedestrian crossing. Both glass entrances open as you approach on foot. Walk through the hall to visit the two cafés, bookshop and toy shop.
- **Visit Toy Harbour.** Find the shop on the town map or walk along Station Avenue past the hot dog stand. The window displays a wooden train, building blocks and a teddy bear. You can buy all three inside.
- **Play boule by the canal.** Follow the signs from the ferry to the gravel court. Press **F** by the throwing circle to join. On your turn, aim with **←** or **→**, use **Tab** to choose a short, medium or long throw, then press **Enter** to throw. Try to land closest to the small yellow ball.
- **Watch two trams meet.** The trams run on separate tracks in opposite directions. In automatic service, they meet at Västra torget and Verkstadstorget. The platforms sit between the tracks. Board or drive the tram on the outer track.
- **Drive the Tvärbanan tram.** Press **F** while driving to request to get off, then drive to the next station. You step onto the platform when the doors open.
- **Cross the canal on Lotten.** Walk down the steps to a landing. When the ferry pulls alongside, press **F** to board. Press **F** during the crossing to get off at the next landing.
- **Take the motorboat.** Choose **Motorboat** on the town map and follow the arrows to the wooden pier on the east quay. Press **F** to board or step ashore when the boat is stopped at the pier. While driving the boat, press **R** to return to its berth.
- **Patrol the canal.** Select **Police boat** on the town map (**F5**) for directions to the east quay parking bay, then follow the arrows on foot to the pier marked **POLIS**. Press **F** to board the police boat. Choose **Take a job** on the phone, press **Space** or the controller’s **A** button, or tap **✓** while stopped in tablet mode to start a patrol. The orange ring on the town map shows your next checkpoint. Slow down at each buoy, then return to the police pier to earn 15 coins. Press **F** when stopped at the pier to step ashore, or **R** to return the boat to its berth.
- **Visit the southern quay.** Follow the promenade past the police pier to the timber restaurant and its terrace. The restaurant lights switch on at night. Two larger vessels are moored on opposite sides of the canal, and the glass tower stands behind the promenade.

![Driving an ambulance through Harbor Town](docs/screenshots/driving.png)

## Around town

Street signs at junction corners use the same names as the turn directions, in the selected language. Look for the blue address plaques beside building entrances and at the roadside for villas, parking areas and other sites.

In **Free exploration**, press **F5** or select **Town map**. Type part of a street name in **Search streets** to filter the list. Accents are optional. If a street name has one typo, the map can suggest a close match. If there is only one suggestion, the map selects the street for you. You can also type the house number together with the street name. For a unique match, the map selects both, even if the street name has one typo. Select a house number if needed, then choose **Find address** for directions to the property’s street frontage. Reopen the map to see the selected address and its diamond marker. Choose **Cancel route** to stop address guidance. Enable **Show street names with turn arrows** in Driving settings to see the current street between turn instructions.

![Aerial town map with destination markers and a route to the garage](docs/screenshots/model-survey/stadskarta-flygbild.jpg)

| Bus 74 by the school | Garbage truck passing the fuel station |
| --- | --- |
| ![Red city bus driving past the school](docs/screenshots/bus-school.jpg) | ![Green garbage truck on the road beside the pumps](docs/screenshots/garbage-truck-station.jpg) |
| **Crossing the high bridge** | **Riding past Västra torget** |
| ![White track sports car crossing the canal bridge](docs/screenshots/sports-car-bridge.jpg) | ![A rider on a blue moped in the western district](docs/screenshots/moped-west-square.jpg) |

**Cutting the grass at the picnic meadow**

Your mowing progress in the meadow is saved with the trip.

![Orange ride-on mower at work on the grass](docs/screenshots/mower-meadow.jpg)

[Browse the full vehicle gallery](examples/README.md).

## While you play

A hard crash can stop your vehicle and make smoke rise from the engine. Wait for the tow truck's phone call. The tow takes you to the garage, where you can continue in the same vehicle.

| To do this | Press |
| --- | --- |
| Get in or out of a vehicle | F (or enable F3 in Driving settings) |
| Return to a safe spot if you get stuck on foot or in a vehicle | R |
| Help at a mission stop | Space |
| Jump on foot | E |
| Raise or lower the exterior camera | Page Up or Page Down |
| Open the phone | T |
| Turn the radio on or off | J |
| Skip to the next song, when available | N |
| Pause or resume | P (or enable F7 in Driving settings) |
| Quit | F10 (or F8 in Driving settings), then confirm |

After more than 20 seconds standing still, the camera slowly circles your vehicle or Axel or Alma on foot. Move or adjust the camera to return to your usual view. When you resume a saved trip, the game restores separate camera heights for walking and for vehicles.

Under **Settings → Driving**, you can choose Backspace for recovery, 0 for jumping, 9 and 3 for camera height, or F2 for the phone.

In **Free exploration**, press **F5** or click **Town map**. The map uses a north-up aerial image rendered from the game world, with live position, destination and route markers. Click a place, use **Tab** and **Enter**, or press the shortcut for a destination numbered **0–9**. Press **F5** again to close the map and keep your destination. For the pizzeria, choose **9** and walk through the door. For the hot dog stand, choose **6**, park nearby and follow the arrows on foot to the counter.

The radio switches on when you enter a vehicle. It plays songs in your chosen language. If there are none yet, it plays English songs. When switching to German, Spanish, French, Norwegian Bokmål, or Finnish with the radio on, you hear a brief local station announcement over the music.

The game starts in your system language and falls back to English. To change it, open **Settings** and select the globe. You can also change the weather and season there. Turn on **Show more of the city in the distance** in Settings if you want to see farther down long streets. Turn off **Streetlamp shadows** for smoother driving at night. Streetlamps still light the road.

Daniel Nylander made Harbor Town Rollabout for his children. Its Swedish title is **Full rulle i Sjöstaden**.

## Play from source

Open `project.godot` in Godot 4.8 RC 2 and press **F5**.

The 30.8 m A35 runs on both tram tracks. Choose **Drive the tram** or **Ride the tram** for the main loop, or watch the two trams meet at Västra torget and Verkstadstorget.

In the current source version, the western parking area beside the equipment yard has numbered bays and a wide central aisle onto Station Avenue. The ice cream van, food trucks, moped and shopping trike park there. Smaller vehicles stand nearest the entrance, with larger vehicles farther back.

## Help out

Can you sing a radio song in your language, improve a translation or take a test drive? [See how to contribute](CONTRIBUTE.md).

## License

Harbor Town Rollabout is licensed under the [GNU General Public License, version 3 only](LICENSE) (GPL-3.0-only). Third-party components retain their respective licenses.

### Den förrymda badankan

Kliv ombord på polisbåten och välj **Den förrymda badankan** i telefonen. Kör nära ankan så fästs bogserlinan automatiskt. Kör tillbaka till polisbryggan och sakta ner när du lägger till. Uppdraget har ingen tidsgräns och går att spela igen från telefonen.

### Glass till en snögubbe

Välj **Glass till en snögubbe** i telefonen när du kör glassbilen i fri körning. Följ pilarna till torget. Stanna vid snögubben och öppna telefonen för att lägga på tre kulor snö, en i taget. Du kan också prova jordgubb och se vad som händer.

### Den envisa leksaksbilen

Välj **Den envisa leksaksbilen** i telefonen när du kör bärgaren i fri körning. Följ pilarna till torget. Stanna nära leksaksbilen och välj **Vinscha upp leksaksbilen**. Flaket tippar och vinschen drar upp bilen. Du kan köra vidare med leksaksbilen på flaket eller spela om uppdraget.

### Pannkaksutryckning

Välj **Pannkaksutryckning** i telefonen när du kör stegbilen i fri körning. Följ pilarna till kaféet och stanna. Välj **Höj stegen** och sedan **Vänd pannkakan** när korgen är framme vid taket. Stegen fälls ihop efter landningen.

### Kuddkalas med monstertrucken

Välj **Kuddkalas** i monstertruckens telefon. Trucken flyttas till starten på tävlingsområdet. Kör genom de tre kuddstaplarna och fortsätt rakt uppför rampen för att landa i jättesoffan. Du kan backa och ta om en stapel när du vill. Välj **Kuddkalas** igen för en ny runda.

### Kvällsparaden

Kör ett vägfordon i fri körning och välj **Kvällsparad** i telefonen. Kör till Västra torget, Lindparken och Verkstadstorget och tuta en gång vid varje markerad hållplats. Du kan ta dem i vilken ordning du vill. Öppna telefonen igen och välj brandbilen eller glassbilen som ledarfordon. Kameran följer kortegen medan spårvagnspassagerarna dansar i sätena. Vill du köra vidare direkt kan du välja **Avsluta paraden** i telefonen.
