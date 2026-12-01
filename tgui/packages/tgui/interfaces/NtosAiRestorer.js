import { NtosWindow } from '../layouts';
import { AiRestorerWorkspace } from './AiOverhaul/AiRestorer';

export const NtosAiRestorer = () => {
  return (
    <NtosWindow width={470} height={550}>
      <NtosWindow.Content fitted className="AiOS">
        <AiRestorerWorkspace />
      </NtosWindow.Content>
    </NtosWindow>
  );
};
