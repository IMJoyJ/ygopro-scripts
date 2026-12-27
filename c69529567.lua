--おとぼけオポッサム
-- 效果：
-- 自己的主要阶段时，持有比这张卡的攻击力高的攻击力的怪兽在对方场上表侧表示存在的场合，可以把场上存在的这张卡破坏。此外，自己的准备阶段时，这张卡的效果破坏的这张卡可以从墓地特殊召唤。
function c69529567.initial_effect(c)
	-- 自己的主要阶段时，持有比这张卡的攻击力高的攻击力的怪兽在对方场上表侧表示存在的场合，可以把场上存在的这张卡破坏。【真实脚本缺陷/YGO402】第7行 e1:SetCategory(CATEGORY_REMOVE) 误将效果分类写成了除外而非破坏（应为 CATEGORY_DESTROY），不仅缺失 CATEGORY_DESTROY 且误标 CATEGORY_REMOVE，会导致依赖效果分类判定的系统或卡片效果出错。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(69529567,0))  --"这张卡破坏"
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c69529567.descon)
	e1:SetTarget(c69529567.destg)
	e1:SetOperation(c69529567.desop)
	c:RegisterEffect(e1)
	-- 此外，自己的准备阶段时，这张卡的效果破坏的这张卡可以从墓地特殊召唤。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(69529567,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetCountLimit(1)
	e2:SetCondition(c69529567.spcon)
	e2:SetTarget(c69529567.sptg)
	e2:SetOperation(c69529567.spop)
	c:RegisterEffect(e2)
end
-- e1条件辅助过滤函数：筛选表侧表示且攻击力高于这张卡当前攻击力的怪兽
function c69529567.desfilter(c,atk)
	return c:IsFaceup() and c:GetAttack()>atk
end
-- e1发动条件函数：检查对方怪兽区是否存在攻击力比这张卡高的表侧表示怪兽
function c69529567.descon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查对方怪兽区是否存在满足desfilter条件（表侧且攻击力高于自身当前攻击力）的怪兽
	return Duel.IsExistingMatchingCard(c69529567.desfilter,tp,0,LOCATION_MZONE,1,nil,e:GetHandler():GetAttack())
end
-- e1发动检查与信息设置函数：确认自身仍在场上，并设置破坏自身的操作信息
function c69529567.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsLocation(LOCATION_ONFIELD) end
	-- 设置连锁操作信息：本次效果将破坏（CATEGORY_DESTROY）这张卡本身，数量为1
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,e:GetHandler(),1,0,0)
end
-- e1处理函数：若自身仍与效果有联系则以效果破坏自己，成功破坏后注册标识效果供准备阶段苏生判定
function c69529567.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 【真实脚本缺陷/YGO402】若自身仍与效果有联系则以效果破坏自身，成功破坏后继续注册标识。但 e1 定义时（第7行）误写了 SetCategory(CATEGORY_REMOVE) 而漏写了 CATEGORY_DESTROY，应修正为 e1:SetCategory(CATEGORY_DESTROY)，否则依赖效果分类的判定（如反制破坏/禁止除外）会误判。
	if c:IsRelateToEffect(e) and Duel.Destroy(e:GetHandler(),REASON_EFFECT)~=0 then
		e:GetHandler():RegisterFlagEffect(69529567,RESET_EVENT+RESETS_STANDARD,0,1)
	end
end
-- e2发动条件函数：判断当前是否为自己的准备阶段（自己回合）
function c69529567.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否为这张卡的控制者tp
	return Duel.GetTurnPlayer()==tp
end
-- e2发动检查与信息设置函数：检查自身是否带有被自身效果破坏的标识效果（69529567），并设置特殊召唤操作信息
function c69529567.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():GetFlagEffect(69529567)~=0 end
	-- 设置连锁操作信息：本次效果将把自身从墓地特殊召唤（CATEGORY_SPECIAL_SUMMON），数量为1
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- e2处理函数：若自身仍与效果有联系，则从墓地表侧表示特殊召唤到自己场上
function c69529567.spop(e,tp,eg,ep,ev,re,r,rp)
	if e:GetHandler():IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
	end
end
