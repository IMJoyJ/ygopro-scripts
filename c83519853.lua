--魔聖騎士皇ランスロット
-- 效果：
-- 调整＋调整以外的「圣骑士」怪兽1只以上
-- ①：「魔圣骑士皇 兰斯洛特」在自己场上只能有1只表侧表示存在。
-- ②：这张卡同调召唤成功时才能发动。从卡组选1张「圣剑」装备魔法卡给这张卡装备。
-- ③：这张卡战斗破坏怪兽送去墓地的战斗阶段结束时才能发动。从卡组把1张「圣骑士」卡或者「圣剑」卡加入手卡。
function c83519853.initial_effect(c)
	c:SetUniqueOnField(1,0,83519853)
	-- 设置同调召唤手续：1只调整＋1只以上调整以外的「圣骑士」怪兽。
	aux.AddSynchroProcedure(c,nil,aux.NonTuner(Card.IsSetCard,0x107a),1)
	c:EnableReviveLimit()
	-- ②：这张卡同调召唤成功时才能发动。从卡组选1张「圣剑」装备魔法卡给这张卡装备。（注意脚本缺陷：c83519853.filter 缺少 not c:IsForbidden() 校验，违背禁止令裁定，详见第 56 行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(83519853,0))  --"装备"
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetCondition(c83519853.condition)
	e1:SetTarget(c83519853.target)
	e1:SetOperation(c83519853.operation)
	c:RegisterEffect(e1)
	-- ③的前置记录效果（不入连锁）：这张卡战斗破坏怪兽送去墓地时，给自己附加本回合有效的标记，供③效果在战斗阶段结束时检测。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e2:SetCondition(c83519853.regcon)
	e2:SetOperation(c83519853.regop)
	c:RegisterEffect(e2)
	-- ③：这张卡战斗破坏怪兽送去墓地的战斗阶段结束时才能发动。从卡组把1张「圣骑士」卡或者「圣剑」卡加入手卡。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(83519853,1))  --"检索"
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_BATTLE)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCondition(c83519853.thcon)
	e3:SetTarget(c83519853.thtg)
	e3:SetOperation(c83519853.thop)
	c:RegisterEffect(e3)
end
-- 判断发动条件：这张卡必须是同调召唤上场的。
function c83519853.condition(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_SYNCHRO)
end
-- 过滤可装备的卡：必须是「圣剑」装备魔法卡且能以目标怪兽 ec 作为装备对象。（脚本缺陷：缺少 not c:IsForbidden() 校验，从卡组直接 Duel.Equip 置入场上可能绕过「禁止令」等禁止效果）
function c83519853.filter(c,ec)
	return c:IsSetCard(0x207a) and c:IsType(TYPE_EQUIP) and c:CheckEquipTarget(ec)
end
-- ②效果的目标检查：发动前确认自己魔陷区有空位，且卡组存在满足 c83519853.filter 的「圣剑」装备魔法卡。
function c83519853.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己魔法与陷阱区域是否至少有1个空位。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 检查自己卡组是否存在可装备给这张卡的「圣剑」装备魔法卡。
		and Duel.IsExistingMatchingCard(c83519853.filter,tp,LOCATION_DECK,0,1,nil,e:GetHandler()) end
end
-- ②效果的处理：若魔陷区仍有空位且这张卡仍在场上表侧表示并与本效果关联，从卡组选1张「圣剑」装备魔法卡装备给这张卡。（注意：缺少 not c:IsForbidden() 校验）
function c83519853.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 结算时再次检查自己魔法与陷阱区域是否仍有空位，没有则中止处理。
	if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
	local c=e:GetHandler()
	if c:IsFacedown() or not c:IsRelateToEffect(e) then return end
	-- 提示自己玩家选择要装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己卡组选择1张可装备给这张卡的「圣剑」装备魔法卡。
	local g=Duel.SelectMatchingCard(tp,c83519853.filter,tp,LOCATION_DECK,0,1,1,nil,c)
	local tc=g:GetFirst()
	if tc then
		-- 把选中的「圣剑」卡作为自己的装备卡装备给这张卡。【脚本缺陷 YGO382】场外（卡组）卡经 Duel.Equip 置入场上，但 c83519853.filter 缺少 not c:IsForbidden() 校验；ocgcore 的 field::equip 与 CheckEquipTarget 均不检查 STATUS_FORBIDDEN，会导致受「禁止令」宣言的卡仍被错误装备（违背裁定 fid=14185/14310）。正确思路：在 filter 中补加 not c:IsForbidden()，或在结算 Equip 前检查。
		Duel.Equip(tp,tc,c)
	end
end
-- 记录效果的发动条件：自身仍在场上参与战斗，战斗对象是怪兽且已送去墓地。
function c83519853.regcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	return c:IsRelateToBattle() and bc:IsLocation(LOCATION_GRAVE) and bc:IsType(TYPE_MONSTER)
end
-- 给这张卡注册临时标记（flag 83519853），持续到离场、变成里侧表示或本回合结束。
function c83519853.regop(e,tp,eg,ep,ev,re,r,rp)
	e:GetHandler():RegisterFlagEffect(83519853,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1)
end
-- ③效果的发动条件：检查这张卡在本回合是否已注册过“战破怪兽送去墓地”的标记。
function c83519853.thcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():GetFlagEffect(83519853)~=0
end
-- ③效果的检索过滤：筛选卡名含有「圣骑士」或「圣剑」且能够加入手卡的卡。
function c83519853.thfilter(c)
	return c:IsSetCard(0x107a,0x207a) and c:IsAbleToHand()
end
-- ③效果的目标检查与操作信息登记：确认卡组存在符合条件的检索目标，并登记从卡组加入手卡的操作信息。
function c83519853.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己卡组是否存在可加入手卡的「圣骑士」卡或「圣剑」卡。
	if chk==0 then return Duel.IsExistingMatchingCard(c83519853.thfilter,tp,LOCATION_DECK,0,1,nil) end
	-- 设置本次连锁的操作信息：预计从自己卡组将1张卡加入手卡（用于灰流丽、王谷等效果的判定）。
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
-- ③效果的处理：从卡组选1张「圣骑士」卡或「圣剑」卡加入手卡，并给对方确认。
function c83519853.thop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示自己玩家选择要加入手卡的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)  --"请选择要加入手牌的卡"
	-- 让玩家从自己卡组选择1张可加入手卡的「圣骑士」卡或「圣剑」卡。
	local g=Duel.SelectMatchingCard(tp,c83519853.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if g:GetCount()>0 then
		-- 将选中的卡以效果原因加入持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		-- 向对方玩家展示刚加入手卡的卡。
		Duel.ConfirmCards(1-tp,g)
	end
end
