import './ForgeVendor.scss';

import type { MouseEvent } from 'react';

import { useBackend } from '../backend';
import { Button } from '../components';
import { dragStartHandler } from '../drag';
import { Window } from '../layouts';

export const ForgeVendor = () => {
  const { act, data } = useBackend<any>();
  const { points = 0, products = [], message } = data;

  const beginWindowDrag = (event: MouseEvent<HTMLElement>) => {
    if (event.button !== 0) {
      return;
    }
    const target = event.target as HTMLElement;
    if (target.closest('button, .Button, input, a')) {
      return;
    }
    dragStartHandler(event);
  };

  const categories: string[] = [];
  for (const product of products) {
    if (!categories.includes(product.category)) {
      categories.push(product.category);
    }
  }

  return (
    <Window width={940} height={700} theme="ntos">
      <Window.Content fitted scrollable={false}>
        <div className="ForgeVendor">
          <header className="ForgeVendor__head" onMouseDown={beginWindowDrag}>
            <div className="ForgeVendor__brand">
              <span className="ForgeVendor__mark">
                <svg viewBox="0 0 32 32" aria-hidden="true">
                  <path d="M5 9h22v20H5z" fill="currentColor" />
                  <path d="M3 6h26v4H3z" fill="currentColor" opacity=".7" />
                  <path d="M9 15h14v9H9z" fill="#1b211e" />
                  <circle cx="16" cy="19" r="2.6" fill="currentColor" />
                </svg>
              </span>
              <div>
                <small>КУЗНЕЧНЫЙ ЦЕХ · CARGO</small>
                <b>Терминал снабжения</b>
              </div>
            </div>

            <div className="ForgeVendor__points">
              <span>КУЗНЕЧНЫЕ ОЧКИ</span>
              <b>{points}</b>
            </div>

            <span className="ForgeVendor__dragGrip" />
            <Button className="ForgeVendor__close" icon="xmark" onClick={() => act('close')} />
          </header>

          <main className="ForgeVendor__layout">
            <div className="ForgeVendor__catalog">
              {categories.map((category) => (
                <section key={category} className="ForgeVendor__section">
                  <div className="ForgeVendor__sectionHead">
                    <span>{category.toUpperCase()}</span>
                    <em>{products.filter((product) => product.category === category).length}</em>
                  </div>
                  <div className="ForgeVendor__grid">
                    {products
                      .filter((product) => product.category === category)
                      .map((product) => (
                        <div
                          key={product.id}
                          className={`ForgeVendor__product ${product.available ? 'is-available' : ''}`}>
                          <div className="ForgeVendor__art">
                            {product.icon ? (
                              <img
                                alt={product.name}
                                src={`data:image/png;base64,${product.icon}`}
                              />
                            ) : (
                              <span>◆</span>
                            )}
                          </div>
                          <div className="ForgeVendor__copy">
                            <b>{product.name}</b>
                            <small>{product.desc}</small>
                            <em>
                              {product.price} очк. · склад {product.stock}
                              {product.amount > 1 ? ` · x${product.amount}` : ''}
                            </em>
                          </div>
                          <Button
                            className="ForgeVendor__buy"
                            icon="shopping-cart"
                            content={product.stock > 0 ? 'КУПИТЬ' : 'НЕТ'}
                            onClick={() => act('buy', { id: product.id })}
                            disabled={!product.available}
                          />
                        </div>
                      ))}
                  </div>
                </section>
              ))}
            </div>

            <footer className="ForgeVendor__footer">
              <span>{message || 'Выберите товар. Очки списываются сразу.'}</span>
              <em>Очки начисляются за слитки, ковку и очистку.</em>
            </footer>
          </main>
        </div>
      </Window.Content>
    </Window>
  );
};
