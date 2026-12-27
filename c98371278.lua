--DMZドラゴン
-- 效果：
-- ①：1回合1次，以自己墓地1只4星以下的龙族怪兽和自己场上1只龙族怪兽为对象才能发动。作为对象的墓地的怪兽当作攻击力上升500的装备卡使用给作为对象的场上的怪兽装备。
-- ②：有装备卡装备的自己怪兽攻击的伤害步骤结束时，把墓地的这张卡除外才能发动。那只自己怪兽的装备卡全部破坏。破坏的场合，那只怪兽只再1次可以继续攻击。
function c98371278.initial_effect(c)
	-- ①：1回合1次，以自己墓地1只4星以下的龙族怪兽和自己场上1只龙族怪兽为对象才能发动。作为对象的墓地的怪兽当作攻击力上升500的装备卡使用给作为对象的场上的怪兽装备。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(98371278,0))
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCountLimit(1)
	e1:SetTarget(c98371278.eqtg)
	e1:SetOperation(c98371278.eqop)
	c:RegisterEffect(e1)
	-- ②：有装备卡装备的自己怪兽攻击的伤害步骤结束时，把墓地的这张卡除外才能发动。那只自己怪兽的装备卡全部破坏。破坏的场合，那只怪兽只再1次可以继续攻击。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(98371278,1))
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DAMAGE_STEP_END)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCondition(c98371278.atkcon)
	-- 设置发动代价：将墓地的这张卡自身除外（aux.bfgcost）。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(c98371278.atktg)
	e2:SetOperation(c98371278.atkop)
	c:RegisterEffect(e2)
end
-- 过滤条件：筛选种族为龙族且等级4以下的怪兽。
function c98371278.eqfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsLevelBelow(4)
end
-- 过滤条件：筛选表侧表示且种族为龙族的怪兽。
function c98371278.tgfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_DRAGON)
end
-- ①效果的目标选择与发动检测函数：不能在二次取对象分支（chkc）下调用，先检查发动条件再依次选择墓地与场上的对象。
function c98371278.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 发动检测：确认自己魔法与陷阱区域至少有1个空位用于放置装备卡。
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0
		-- 发动检测：确认自己墓地存在至少1只符合eqfilter（4星以下龙族）的可选对象怪兽。
		and Duel.IsExistingTarget(c98371278.eqfilter,tp,LOCATION_GRAVE,0,1,nil)
		-- 发动检测：确认自己场上存在至少1只符合tgfilter（表侧表示龙族）的可选对象怪兽。
		and Duel.IsExistingTarget(c98371278.tgfilter,tp,LOCATION_MZONE,0,1,nil) end
	-- 提示玩家选择要当作装备卡装备的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
	-- 让玩家从自己墓地选择1只4星以下龙族怪兽作为对象并记录到变量g。
	local g=Duel.SelectTarget(tp,c98371278.eqfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	-- 提示玩家选择装备的对象怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己场上选择1只表侧表示龙族怪兽作为对象。
	Duel.SelectTarget(tp,c98371278.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
	-- 登记操作信息：预计执行装备操作，对象为所选墓地怪兽，数量为1。
	Duel.SetOperationInfo(0,CATEGORY_EQUIP,g:GetFirst(),1,0,0)
	-- 登记操作信息：预计涉及卡片离开墓地，对象为所选墓地怪兽，数量为1。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g:GetFirst(),1,0,0)
end
-- ①效果的结算处理函数：取出墓地与场上的对象卡，满足条件时将其当作装备卡装备并赋予装备限制与上升500攻击力的效果。
function c98371278.eqop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 从当前连锁对象卡片组中筛选出位于墓地的对象卡记为tc1。
	local tc1=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsLocation,nil,LOCATION_GRAVE):GetFirst()
	-- 从当前连锁对象卡片组中筛选出位于怪兽区的对象卡记为tc2。
	local tc2=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsLocation,nil,LOCATION_MZONE):GetFirst()
	-- 检查tc1与tc2均存在、tc1仍与本效果相关联且不受王家长眠之谷限制；缺陷提示：此处未校验tc2:IsRelateToEffect(e)，若tc2离场又返回场上仍会被错误视作原对象。
	if tc1 and tc2 and tc1:IsRelateToEffect(e) and aux.NecroValleyFilter()(tc1) then
		-- 【缺陷警告 / YGO382 确认属真实缺陷】尝试将tc1当作装备卡装备给tc2，失败则中止；但ocgcore的field::equip（operations.cpp:1364）不校验STATUS_FORBIDDEN，若tc1受禁止令等效果适用仍会被非法置入场上，违背裁定（fid=14185/14310），正确写法应在eqop判断中加入not tc1:IsForbidden()（并视裁定确认是否同步限制选对象）。
		if not Duel.Equip(tp,tc1,tc2) then return end
		-- 当作装备卡使用给作为对象的场上的怪兽装备（为tc1赋予仅限装备给tc2的装备限制效果EFFECT_EQUIP_LIMIT）。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_EQUIP_LIMIT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD)
		e1:SetValue(c98371278.eqlimit)
		e1:SetLabelObject(tc2)
		tc1:RegisterEffect(e1)
		-- 当作攻击力上升500的装备卡使用（为tc1赋予装备效果EFFECT_UPDATE_ATTACK，使装备怪兽攻击力上升500）。
		local e2=Effect.CreateEffect(c)
		e2:SetType(EFFECT_TYPE_EQUIP)
		e2:SetCode(EFFECT_UPDATE_ATTACK)
		e2:SetValue(500)
		e2:SetReset(RESET_EVENT+RESETS_STANDARD)
		tc1:RegisterEffect(e2)
	end
end
-- 装备限制判定函数：仅允许装备到通过LabelObject记录的指定对象怪兽tc2上。
function c98371278.eqlimit(e,c)
	return c==e:GetLabelObject()
end
-- ②效果的发动条件函数：取得当前攻击怪兽，确认其控制者为自己、装备有装备卡且满足可继续攻击的条件。
function c98371278.atkcon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗进行攻击的怪兽卡记为at。
	local at=Duel.GetAttacker()
	return at:IsControler(tp) and at:GetEquipCount()>0 and at:IsChainAttackable()
end
-- ②效果的目标与操作信息函数：检查发动时必定通过，获取攻击怪兽的装备卡组并登记破坏操作信息。
function c98371278.atktg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 获取当前攻击怪兽所装备的全部装备卡组记为g。
	local g=Duel.GetAttacker():GetEquipGroup()
	-- 登记操作信息：预计破坏攻击怪兽的全部装备卡g，数量为#g。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
-- ②效果的结算处理函数：取得当前攻击怪兽及其装备卡组，若其仍为自己怪兽且成功破坏至少1张装备卡，则使其可再进行1次攻击。
function c98371278.atkop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本次战斗进行攻击的怪兽卡记为at。
	local at=Duel.GetAttacker()
	local g=at:GetEquipGroup()
	-- 确认攻击怪兽仍受自己控制，并对装备卡组g执行效果破坏且实际破坏数量大于0。
	if at:IsControler(tp) and Duel.Destroy(g,REASON_EFFECT)>0 then
		-- 使该攻击怪兽只再1次可以继续攻击。
		Duel.ChainAttack()
	end
end
