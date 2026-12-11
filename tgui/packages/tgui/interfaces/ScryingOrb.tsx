import { useBackend } from '../backend';
import { Button, LabeledList, Section } from '../components';
import { Window } from '../layouts';

export const ScryingOrb = (props, context) => {
  const { act, data } = useBackend(context);
  const { targets = [] } = data;

  return (
    <Window width={450} height={450}>
      <Window.Content scrollable>
        <Section title="Bound Souls">
          {targets.length ? (
            <LabeledList>
              {targets.map((entry) => (
                <LabeledList.Item
                  key={entry.ref}
                  label={entry.name}
                >
                  <Button
                    content={entry.selected ? 'Selected' : 'Select'}
                    onClick={() =>
                      act('select', {
                        target_ref: entry.ref,
                      })
                    }
                  />

                  <Button
                    content={
                      entry.pending_delete
                        ? 'Confirm Deletion'
                        : 'Delete'
                    }
                    onClick={() =>
                      act(
                        entry.pending_delete
                          ? 'confirm_delete'
                          : 'request_delete',
                        {
                          target_ref: entry.ref,
                        }
                      )
                    }
                  />

                  {entry.pending_delete && (
                    <Button
                      content="Cancel"
                      onClick={() => act('cancel_delete')}
                    />
                  )}
                </LabeledList.Item>
              ))}
            </LabeledList>
          ) : (
            'No souls have been bound to this orb.'
          )}
        </Section>

        <Section>
          <Button
            content="Close Window"
            onClick={() => act('close')}
          />
        </Section>
      </Window.Content>
    </Window>
  );
};