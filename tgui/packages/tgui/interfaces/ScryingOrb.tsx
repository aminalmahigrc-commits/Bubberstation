import { Button, LabeledList, Section } from 'tgui-core/components';
import { useBackend } from '../backend';
import { Window } from '../layouts';

export const ScryingOrb = (props, context) => {
  const { act, data } = useBackend();
  const { targets = [], selected_target_name, is_scrying, can_scry } = data;
  return (
    <Window width={450} height={450}>
      <Window.Content scrollable>
        <Section title="Bound Souls">
          {targets.length ? (
            <LabeledList>
              {targets.map((entry) => (
                <LabeledList.Item key={entry.ref} label={entry.name}>
                  <Button
                    selected={entry.selected}
                    content={entry.selected ? 'Selected' : 'Select'}
                    onClick={() =>
                      act('select', {
                        target_ref: entry.ref,
                      })
                    }
                  />

                  <Button
                    content={
                      entry.pending_delete ? 'Confirm Deletion' : 'Delete'
                    }
                    onClick={() =>
                      act(
                        entry.pending_delete
                          ? 'confirm_delete'
                          : 'request_delete',
                        {
                          target_ref: entry.ref,
                        },
                      )
                    }
                  />

                  {entry.pending_delete ? (
                    <Button onClick={() => act('cancel_delete')}>Cancel</Button>
                  ) : null}
                </LabeledList.Item>
              ))}
            </LabeledList>
          ) : (
            'No souls have been bound to this orb.'
          )}
        </Section>
        <Section title="Scrying">
          {is_scrying ? (
            <Button color="red" onClick={() => act('stop_scry')}>
              Return to Your Body
            </Button>
          ) : selected_target_name ? (
            <>
              <Button
                color="green"
                disabled={!can_scry}
                onClick={() => act('scry')}
              >
                Scry on {selected_target_name}
              </Button>

              {!can_scry ? (
                <div>
                  The selected soul currently has no available living body to
                  observe.
                </div>
              ) : null}
            </>
          ) : (
            'Select a registered soul first.'
          )}
        </Section>
      </Window.Content>
    </Window>
  );
};
