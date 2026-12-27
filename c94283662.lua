--トランス・デーモン
-- 效果：
-- ①：1回合1次，自己主要阶段才能发动。从手卡丢弃1只恶魔族怪兽，这张卡的攻击力直到回合结束时上升500。
-- ②：自己场上的这张卡被破坏送去墓地时，以除外的1只自己的暗属性怪兽为对象才能发动。那只怪兽加入手卡。
function c94283662.initial_effect(c)
	-- ①：1回合1次，自己主要阶段才能发动。从手卡丢弃1只恶魔族怪兽，这张卡的攻击力直到回合结束时上升500。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(94283662,0))  --"攻击上升"
	e1:SetCategory(CATEGORY_HANDES_SELF+CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetCountLimit(1)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTarget(c94283662.target)
	e1:SetOperation(c94283662.operation)
	c:RegisterEffect(e1)
	-- ②：自己场上的这张卡被破坏送去墓地时，以除外的1只自己的暗属性怪兽为对象才能发动。那只怪兽加入手卡。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(94283662,1))  --"加入手卡"
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCondition(c94283662.thcon)
	e2:SetTarget(c94283662.thtg)
	e2:SetOperation(c94283662.thop)
	c:RegisterEffect(e2)
end
-- 定义丢弃过滤函数 dfilter：筛选手卡中的恶魔族怪兽且可被丢弃。注：此处 c:IsDiscardable() 省略参数默认按 REASON_COST 判定（ocgcore/libcard.cpp:2597，会额外校验 EFFECT_CANNOT_USE_AS_COST），而第35行实际以 REASON_EFFECT+REASON_DISCARD 丢弃，严格来说应写成 c:IsDiscardable(REASON_EFFECT)。
function c94283662.dfilter(c)
	return c:IsRace(RACE_FIEND) and c:IsDiscardable()
end
-- 定义①效果的 target 函数：检查手卡中是否有满足 dfilter 的恶魔族怪兽，并登记丢弃自己手卡的操作信息。
function c94283662.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 在 chk==0 校验阶段确认自己手卡存在至少1只可丢弃的恶魔族怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(c94283662.dfilter,tp,LOCATION_HAND,0,1,nil) end
	-- 设置连锁0的操作信息：声明预计从自己（tp）手卡丢弃1张卡（CATEGORY_HANDES_SELF）。
	Duel.SetOperationInfo(0,CATEGORY_HANDES_SELF,nil,0,tp,1)
end
-- 定义①效果的 operation 函数：从手卡效果丢弃1只恶魔族怪兽，成功后若这张卡仍在场上表侧表示且与本效果有关联，则使其攻击力直到回合结束上升500。
function c94283662.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 让玩家 tp 选择并丢弃1只满足 dfilter 的手卡恶魔族怪兽（REASON_EFFECT+REASON_DISCARD，与上升攻击力视为同时处理）。
	local ct=Duel.DiscardHand(tp,c94283662.dfilter,1,1,REASON_EFFECT+REASON_DISCARD,nil)
	if ct>0 and c:IsFaceup() and c:IsRelateToEffect(e) then
		-- 这张卡的攻击力直到回合结束时上升500。（为自身创建单卡攻击力上升500效果；注意第39行错误设置了 EFFECT_FLAG_CANNOT_DISABLE，与第41行 RESET_DISABLE 矛盾且违背 FAQ 18191。）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		-- 【真实缺陷 / YGO102 & FAQ 18191】第39行 EFFECT_FLAG_CANNOT_DISABLE 与本行 RESET_DISABLE 严重自相矛盾：ocgcore 的 effect::reset（effect.cpp:629-638）与 card::add_effect（card.cpp:1766-1768）对 owner==handler 的 RESET_DISABLE 均不检查 EFFECT_FLAG_CANNOT_DISABLE，导致这张卡效果被无效时 e1 仍会被清除。按官方裁定 FAQ 18191，仅改变自身攻防的怪兽效果在怪兽效果被无效时应失效且不再恢复，故本行 RESET_DISABLE 必须保留，应删除第39行的 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)
		e1:SetValue(500)
		c:RegisterEffect(e1)
	end
end
-- 定义②效果的发动条件函数 thcon：检查这张卡是因为破坏送去墓地（bit.band(r,REASON_DESTROY)>0），且此前位于自己场上。
function c94283662.thcon(e,tp,eg,ep,ev,re,r,rp)
	return bit.band(r,REASON_DESTROY)>0
		and e:GetHandler():IsPreviousLocation(LOCATION_ONFIELD)
		and e:GetHandler():IsPreviousControler(tp)
end
-- 定义回收过滤函数 filter：筛选表侧表示除外、暗属性且可加入手卡的怪兽。
function c94283662.filter(c)
	return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_DARK) and c:IsAbleToHand()
end
-- 定义②效果的 target 函数：校验转移对象合法性、检查自己除外区是否存在目标，选取1只并登记加入手卡的操作信息。
function c94283662.thtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_REMOVED) and c94283662.filter(chkc) end
	-- 在 chk==0 校验阶段确认自己除外区存在至少1只可成为对象的表侧暗属性怪兽。
	if chk==0 then return Duel.IsExistingTarget(c94283662.filter,tp,LOCATION_REMOVED,0,1,nil) end
	-- 向玩家 tp 发送提示信息：请选择要加入手牌的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家 tp 在自己除外区选择1只满足 filter 的暗属性怪兽作为连锁对象。
	local g=Duel.SelectTarget(tp,c94283662.filter,tp,LOCATION_REMOVED,0,1,1,nil)
	-- 设置连锁0的操作信息：声明将选中对象 g 加入手卡（CATEGORY_TOHAND）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,g,g:GetCount(),0,0)
end
-- 定义②效果的 operation 函数：若对象仍在场（此处指除外区）且与本效果有关联，则将其加入手卡。
function c94283662.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取②效果发动时指定的第1个连锁对象 tc。
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		-- 确认 tc 存在且仍与本效果有联系后，以效果（REASON_EFFECT）将其加入持有者手卡。
		Duel.SendtoHand(tc,nil,REASON_EFFECT)
	end
end
