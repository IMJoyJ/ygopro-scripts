--ラスタライガー
-- 效果：
-- 衍生物以外的怪兽2只以上
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以自己或者对方的墓地1只连接怪兽为对象才能发动。这张卡的攻击力直到回合结束时上升那只怪兽的攻击力数值。
-- ②：把这张卡所连接区的自己怪兽任意数量解放才能发动。选解放的怪兽数量的场上的卡破坏。
function c88000953.initial_effect(c)
	c:EnableReviveLimit()
	-- 定义连接召唤手续：使用2只以上衍生物（TYPE_TOKEN）以外的怪兽
	aux.AddLinkProcedure(c,aux.NOT(aux.FilterBoolFunction(Card.IsLinkType,TYPE_TOKEN)),2)
	-- 对应效果原文：这个卡名的①②的效果1回合各能使用1次。①：以自己或者对方的墓地1只连接怪兽为对象才能发动。这张卡的攻击力直到回合结束时上升那只怪兽的攻击力数值。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(88000953,0))  --"攻击力上升"
	e1:SetCategory(CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,88000953)
	e1:SetTarget(c88000953.atktg)
	e1:SetOperation(c88000953.atkop)
	c:RegisterEffect(e1)
	-- 对应效果原文：②：把这张卡所连接区的自己怪兽任意数量解放才能发动。选解放的怪兽数量的场上的卡破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(88000953,1))  --"卡片破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,88000954)
	e2:SetCost(c88000953.descost)
	e2:SetTarget(c88000953.destg)
	e2:SetOperation(c88000953.desop)
	c:RegisterEffect(e2)
end
-- 效果①的对象过滤：必须是连接怪兽（TYPE_LINK）且攻击力在1以上（攻击力0的怪兽无法使自身攻击力上升故不能作为对象）
function c88000953.atkfilter(c)
	return c:IsType(TYPE_LINK) and c:IsAttackAbove(1)
end
-- 效果①的目标与发动判定：取自己或对方墓地1只符合c88000953.atkfilter的连接怪兽作为对象
function c88000953.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and c88000953.atkfilter(chkc) end
	-- 发动条件检查：确认自己或对方墓地中存在至少1只符合c88000953.atkfilter的可取对象怪兽
	if chk==0 then return Duel.IsExistingTarget(c88000953.atkfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,nil) end
	-- 向发动玩家发送选择提示：「请选择效果的对象」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己或对方墓地选择1只连接怪兽（攻击力1以上）设为本次连锁对象
	Duel.SelectTarget(tp,c88000953.atkfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,1,1,nil)
end
-- 效果①的处理：若自身仍在场上表侧表示且与效果有关联，同时对象怪兽仍与效果有关联，则令自身攻击力直到回合结束时上升对象怪兽的攻击力数值（【真实缺陷 / YGO401】第48行缺少+RESET_DISABLE，详见第48行注释）
function c88000953.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次连锁指定的对象怪兽tc
	local tc=Duel.GetFirstTarget()
	local c=e:GetHandler()
	if c:IsFaceup() and c:IsRelateToEffect(e) and tc:IsRelateToEffect(e) then
		-- 对应效果①：这张卡的攻击力直到回合结束时上升那只怪兽的攻击力数值。（【真实缺陷 / YGO401】第48行SetReset缺少+RESET_DISABLE，详见第48行注释）
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_UPDATE_ATTACK)
		e1:SetValue(tc:GetAttack())
		-- 【真实缺陷 / YGO401】e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)缺少+RESET_DISABLE。原因：本效果虽取墓地怪兽作为数值参照对象，但攻守变化效果仅作用于自身；按官方OCG FAQ 18191，仅适用自身的怪兽攻守变化效果在自身效果被《无限泡影》《效果遮蒙者》等无效时应失效且无效结束后不再恢复。影响：在ocgcore中缺少RESET_DISABLE会导致临时无效期间加攻消失、但临时无效结束后effect::is_available()重新返回true，攻击力在回合结束前错误回弹。正确思路：改为e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_DISABLE+RESET_PHASE+PHASE_END)。
		e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
		c:RegisterEffect(e1)
	end
end
-- 效果②的单一解放候选过滤：该怪兽须在所连接区组g内，且除去该怪兽（及仅装备于它的装备卡）后场上仍至少有1张卡可供破坏
function c88000953.costfilter(c,tp,g)
	return g:IsContains(c)
		-- 确认除去候选卡c及仅装备在c上的装备卡后，场上仍存在至少1张符合c88000953.desfilter的可破坏卡
		and Duel.IsExistingMatchingCard(c88000953.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,c,Group.FromCards(c))
end
-- 排除即将随被解放怪兽g一同送去墓地的装备卡：若c是装备卡且其装备对象在待解放组g中，则不计入可破坏卡片数量
function c88000953.desfilter(c,g)
	local ec=c:GetEquipTarget()
	return not ec or not g:IsContains(ec)
end
-- 解放子集校验：确认选出的待解放怪兽组g全部合法可解放，且除去g及仅装备于g上的卡后场上仍至少有g:GetCount()张卡可供破坏
function c88000953.fselect(g,tp)
	-- 检查排除g及随g离场的装备卡后，场上剩余卡数是否不少于拟解放怪兽数g:GetCount()
	return Duel.IsExistingMatchingCard(c88000953.desfilter,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,g:GetCount(),g,g)
		-- 确认所选怪兽组g中的#g张卡均在可解放范围内（兼容代替解放限制）
		and Duel.CheckReleaseGroup(tp,aux.IsInGroup,#g,nil,g)
end
-- 效果②的发动代价：确认所连接区存在可合法解放且不致无卡可炸的怪兽，选择任意数量解放，处理额外解放次数，并将实际解放数量写入e:SetLabel
function c88000953.descost(e,tp,eg,ep,ev,re,r,rp,chk)
	local lg=e:GetHandler():GetLinkedGroup()
	-- 发动条件检查：确认自己场上存在至少1只处于这张卡所连接区且满足c88000953.costfilter的可解放怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,c88000953.costfilter,1,nil,tp,lg) end
	-- 获取自己场上所有可解放怪兽并过滤出位于所连接区且满足c88000953.costfilter的候选组rg
	local rg=Duel.GetReleaseGroup(tp):Filter(c88000953.costfilter,nil,tp,lg)
	-- 向发动玩家发送选择提示：「请选择要解放的卡」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	local sg=rg:SelectSubGroup(tp,c88000953.fselect,false,1,rg:GetCount(),tp)
	-- 若所选解放怪兽使用了类似《暗影敌托邦》的代替解放效果，则强制消耗对应效果的使用次数
	aux.UseExtraReleaseCount(sg,tp)
	-- 以代价原因（REASON_COST）将所选怪兽组sg解放，并记录实际解放数量ct
	local ct=Duel.Release(sg,REASON_COST)
	e:SetLabel(ct)
end
-- 效果②的发动登记：获取代价解放的怪兽数ct与当前场上全部卡，登记破坏ct张卡的操作信息
function c88000953.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	local ct=e:GetLabel()
	-- 获取当前双方场上（LOCATION_ONFIELD）的全部卡片组g
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	-- 登记操作信息：预计破坏场上ct张卡（CATEGORY_DESTROY，不取对象）
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,ct,0,0)
end
-- 效果②的处理：若处理时双方场上卡数仍不少于ct，则让玩家从中选出ct张卡并破坏
function c88000953.desop(e,tp,eg,ep,ev,re,r,rp)
	local ct=e:GetLabel()
	-- 重新获取处理时双方场上（LOCATION_ONFIELD）的全部卡片组g
	local g=Duel.GetFieldGroup(tp,LOCATION_ONFIELD,LOCATION_ONFIELD)
	if g:GetCount()>=ct then
		-- 向发动玩家发送选择提示：「请选择要破坏的卡」
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		local dg=g:Select(tp,ct,ct,nil)
		-- 为选出的待破坏卡片组dg显示被选中提示动画（不取对象效果处理时选择）
		Duel.HintSelection(dg)
		-- 以效果原因（REASON_EFFECT）将选出的ct张卡破坏
		Duel.Destroy(dg,REASON_EFFECT)
	end
end
