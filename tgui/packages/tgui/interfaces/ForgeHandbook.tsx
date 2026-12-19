import './ForgeHandbook.scss';

import { useState } from 'react';

import { Icon } from '../components';
import { Window } from '../layouts';
import { GUIDE_TABS, GuidePage, type GuideTab } from './ForgeHandbookContent';

export const ForgeHandbook = () => {
  const [tab, setTab] = useState<GuideTab>('casting');
  const currentTab = GUIDE_TABS.find((item) => item.id === tab);

  return (
    <Window width={960} height={680} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div className="ForgeHandbook">
          <header className="ForgeHandbook__head">
            <div className="ForgeHandbook__headText">
              <b>Forge Handbook</b>
            </div>
            <span className="ForgeHandbook__headNote">издание цеха</span>
          </header>

          <div className="ForgeHandbook__body">
            <nav className="ForgeHandbook__nav">
              {GUIDE_TABS.map((item) => (
                <button
                  key={item.id}
                  type="button"
                  className={`ForgeHandbook__navItem ${tab === item.id ? 'is-active' : ''}`}
                  onClick={() => setTab(item.id)}>
                  <span className="ForgeHandbook__navIcon">
                    <Icon name={item.icon} />
                  </span>
                  <span className="ForgeHandbook__navText">
                    <b>{item.title}</b>
                    <small>{item.subtitle}</small>
                  </span>
                </button>
              ))}
            </nav>

            <div className="ForgeHandbook__page">
              <GuidePage tab={tab} pass={1} />
            </div>
          </div>

          <footer className="ForgeHandbook__foot">
            <span>{currentTab?.title} · Forge Handbook</span>
          </footer>
        </div>
      </Window.Content>
    </Window>
  );
};
