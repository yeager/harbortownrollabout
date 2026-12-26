# Watering tanker workplace

The generic tanker starts at the nursery yard. E toggles the pump and Q switches between the rear fans and the swivelling water gun. Controller users can use A and LB. Drive across the lawn with the fans running or aim the gun at nearby dry cells. Water all three lawn sections to complete the job.

The moisture mask is saved with the vehicle pose and pump mode. The water effect uses the existing spray recording and an instanced droplet mesh. The gun follows the selected dry area before applying water.

## Verification

- The [model review](../model-reviews/watering-tanker-20261226.md) records the references, Bob roof and runtime geometry checks.
- The focused job regression covers driving, fan and gun coverage, completion, restoration and reset. A runtime array-type error found in the first run was corrected and the clean rerun checked.
- The workplace selection, fresh-process save/resume, localization and AMD OpenGL visual checks cover the integrated vehicle.

City frame cost and Windows performance remain unmeasured.
