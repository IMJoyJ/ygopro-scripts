--爆撃獣ファイヤ・ボンバー
-- 效果：
-- 机械族怪兽＋炎族怪兽
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡特殊召唤的场合才能发动。对方场上的攻击力1900以下的怪兽全部破坏。
-- ②：这张卡被送去墓地的场合，以对方场上1只攻击力1900以下的怪兽为对象才能发动。那只怪兽破坏，给与对方那个原本攻击力数值的伤害。
local s,id,o=GetID()
-- 初始化爆击兽 炎弹兽的融合召唤手续与①②两个诱发效果。
function s.initial_effect(c)
	c:EnableReviveLimit()
	-- 注册融合素材要求：机械族怪兽1只＋炎族怪兽1只，允许作为融合素材替代等标准处理（insf=true）。
	aux.AddFusionProcFun2(c,aux.FilterBoolFunction(Card.IsRace,RACE_MACHINE),aux.FilterBoolFunction(Card.IsRace,RACE_PYRO),true)
	-- ①：这张卡特殊召唤的场合才能发动。对方场上的攻击力1900以下的怪兽全部破坏。（1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"怪兽破坏"
	e1:SetCategory(CATEGORY_DESTROY)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SPSUMMON_SUCCESS)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- ②：这张卡被送去墓地的场合，以对方场上1只攻击力1900以下的怪兽为对象才能发动。那只怪兽破坏，给与对方那个原本攻击力数值的伤害。（1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"取对象破坏"
	e2:SetCategory(CATEGORY_DESTROY+CATEGORY_DAMAGE)
	e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetTarget(s.destg2)
	e2:SetOperation(s.desop2)
	c:RegisterEffect(e2)
end
-- 定义过滤函数desfilter：筛选表侧表示且攻击力在1900以下的怪兽。
function s.desfilter(c)
	return c:IsFaceup() and c:IsAttackBelow(1900)
end
-- ①效果的发动条件检查与操作信息设置：确认对方场上有攻击力1900以下的表侧表示怪兽，并登记全部破坏的操作信息。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 发动合法性检查：对方场上至少存在1只表侧表示、攻击力1900以下的怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.desfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 获取对方场上所有表侧表示、攻击力1900以下的怪兽作为将要破坏的卡片组sg。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
	-- 设置连锁操作信息：声明本次效果将破坏卡片组sg中的全部怪兽。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ①效果的处理函数：重新获取对方场上所有表侧表示、攻击力1900以下的怪兽并全部破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 处理时重新获取对方场上满足desfilter条件的怪兽组sg。
	local sg=Duel.GetMatchingGroup(s.desfilter,tp,0,LOCATION_MZONE,nil)
	-- 将卡片组sg中的怪兽全部以效果破坏。
	Duel.Destroy(sg,REASON_EFFECT)
end
-- ②效果的取对象检查与操作信息设置：存在对象转移缺陷（第45行chkc校验缺少对方控制者限定），其余逻辑为选择对方场上1只表侧表示、攻击力1900以下的怪兽并登记破坏及可能发生的伤害操作信息。
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【真实脚本缺陷 / YGO304】对象转移校验chkc缺少控制者限定chkc:IsControler(1-tp)（且用IsOnField而非更严谨的IsLocation(LOCATION_MZONE)），与同函数Duel.IsExistingTarget/SelectTarget仅限对方怪兽区矛盾。影响：若对方发动对象转移类效果（如暗迁士等），可能将本效果对象合法转移至己方场上攻击力1900以下的表侧怪兽。正确思路：改为if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_MZONE) and s.desfilter(chkc) end。
	if chkc then return chkc:IsOnField() and s.desfilter(chkc) end
	-- 发动合法性检查：对方场上至少存在1只可成为对象的表侧表示、攻击力1900以下的怪兽。
	if chk==0 then return Duel.IsExistingTarget(s.desfilter,tp,0,LOCATION_MZONE,1,nil) end
	-- 向自己发送选择提示：请选择要破坏的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让自己在对方怪兽区选择1只表侧表示、攻击力1900以下的怪兽作为效果对象。
	local g=Duel.SelectTarget(tp,s.desfilter,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置连锁操作信息：声明本次效果将破坏对象卡g。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	if math.max(0,g:GetFirst():GetTextAttack())>0 then
		-- 若对象怪兽的印刷攻击力大于0，设置连锁操作信息：声明将给与对方效果伤害（数值待处理时确定）。
		Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,0)
	end
end
-- ②效果的处理函数：破坏仍与效果关联且位于怪兽区的对象怪兽，成功后若其原本攻击力大于0则给与对方该数值的伤害。
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取本效果指定的对象怪兽tc。
	local tc=Duel.GetFirstTarget()
	-- 确认对象怪兽tc仍与本效果有联系、仍在怪兽区，并成功将其以效果破坏。
	if tc:IsRelateToEffect(e) and tc:IsLocation(LOCATION_MZONE) and Duel.Destroy(tc,REASON_EFFECT)~=0 then
		local atk=tc:GetTextAttack()
		if atk>0 then
			-- 按对象怪兽破坏时的原本攻击力（卡片记载攻击力）数值给与对方效果伤害。
			Duel.Damage(1-tp,atk,REASON_EFFECT)
		end
	end
end
