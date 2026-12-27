--ウズヒメの御巫
-- 效果：
-- 3星「御巫」怪兽×2
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。从自己的卡组·墓地把1张装备魔法卡加入手卡。
-- ②：这张卡不会被战斗破坏，这张卡的战斗发生的对自己的战斗伤害由对方代受。
-- ③：这张卡进行攻击的伤害步骤结束时，把这张卡1个超量素材取除才能发动。这张卡可以继续攻击。
local s,id,o=GetID()
-- 注册卡片全部效果：超量召唤手续与苏生限制、①特召时检索或回收装备魔法、②不会被战破且战斗伤害反弹、③攻击后取除素材追加攻击
function s.initial_effect(c)
	-- 3星「御巫」怪兽×2
	aux.AddXyzProcedure(c,aux.FilterBoolFunction(Card.IsSetCard,0x18d),3,2)
	c:EnableReviveLimit()
	-- 这个卡名的①的效果1回合只能使用1次。①：这张卡特殊召唤的场合才能发动。从自己的卡组·墓地把1张装备魔法卡加入手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"加入手卡"
	e1:SetCategory(CATEGORY_SEARCH+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.thtg)
	e1:SetOperation(s.thop)
	c:RegisterEffect(e1)
	-- ②：这张卡不会被战斗破坏
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e2:SetValue(1)
	c:RegisterEffect(e2)
	-- 这张卡的战斗发生的对自己的战斗伤害由对方代受。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_REFLECT_BATTLE_DAMAGE)
	e3:SetValue(1)
	c:RegisterEffect(e3)
	-- ③：这张卡进行攻击的伤害步骤结束时，把这张卡1个超量素材取除才能发动。这张卡可以继续攻击。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(id,2))  --"继续攻击"
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_DAMAGE_STEP_END)
	e4:SetCondition(s.atcon)
	e4:SetCost(s.atcost)
	e4:SetOperation(s.atop)
	c:RegisterEffect(e4)
end
-- 过滤可加入手卡的装备魔法卡
function s.thfilter(c)
	return c:IsType(TYPE_EQUIP) and c:IsAbleToHand()
end
-- ①效果的发动检测与操作信息登记：检查自己卡组或墓地是否存在可回收/检索的装备魔法卡（注意第45行 chk==0 误用 aux.NecroValleyFilter）
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 【缺陷 YGO384】在发动合法性检查阶段（chk==0）误用了 aux.NecroValleyFilter(s.thfilter)；王家长眠之谷仅在效果处理时使受影响的墓地回收无效或不适用，并不禁止此类效果发动（见官方 FAQ fid=14070），若卡组无装备魔法而仅墓地有，此处会错误拦截发动。正确写法：chk==0 应直接传 s.thfilter，仅在 s.thop 处理阶段保留 aux.NecroValleyFilter
	if chk==0 then return Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,nil) end
	-- 登记本次连锁包含从自己卡组或墓地将1张卡加入手卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK+LOCATION_GRAVE)
end
-- ①效果的处理函数：从自己卡组或墓地（处理时经王家长眠之谷过滤）选择1张装备魔法卡加入手卡并给对方确认
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 向己方客户端发送选择提示：请选择要加入手牌的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 从自己卡组或墓地选择1张满足 thfilter 且处理时不受王家长眠之谷影响的装备魔法卡
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_DECK+LOCATION_GRAVE,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将所选装备魔法卡加入自己手卡
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 将加入手卡的装备魔法卡给对方确认
		Duel.ConfirmCards(1-tp,g)
	end
end
-- ③效果的发动条件：自身为此次战斗的攻击怪兽且仍可进行连续攻击
function s.atcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 检查当前攻击者是否为这张卡自身且满足继续攻击条件（ac=0 表示不限制此前攻击次数）
	return Duel.GetAttacker()==c and c:IsChainAttackable(0)
end
-- ③效果的发动代价：检查并取除自身1个超量素材
function s.atcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
-- ③效果的处理函数：赋予自身再次攻击的权利
function s.atop(e,tp,eg,ep,ev,re,r,rp)
	-- 使这张卡可以进行连续攻击
	Duel.ChainAttack()
end
