--四獣層ウォンキー
-- 效果：
-- 4星怪兽×2只以上
-- ①：场上的这张卡不受其他卡的效果影响。
-- ②：这张卡超量召唤的场合或者自己准备阶段发动。从自己卡组上面把3张卡作为这张卡的超量素材。那之后，这张卡作为超量素材中的怪兽数量的以下效果适用。
-- ●4只以下：这张卡的控制权移给对方。
-- ●5只以上：自己受到这张卡持有的超量素材数量×400伤害，自己场上的怪兽全部破坏。
local s,id,o=GetID()
-- 初始化卡片效果：设定4星怪兽×2只以上的超量召唤手续与苏生限制，注册①效果免疫（e1）以及②的自己准备阶段（e2）与超量召唤成功时（e3）两个诱发必发效果。[真实缺陷] e2误设无关的CATEGORY_TODECK且漏设CATEGORY_CONTROL+CATEGORY_DAMAGE+CATEGORY_DESTROY，e3则完全未调用SetCategory，导致相关分类检测失效。
function s.initial_effect(c)
	-- 为这张卡添加超量召唤手续：使用2只以上（最多99只）无条件限制的4星怪兽进行超量召唤。
	aux.AddXyzProcedure(c,nil,4,2,nil,nil,99)
	c:EnableReviveLimit()
	-- ①：场上的这张卡不受其他卡的效果影响。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	-- ②：自己准备阶段发动。从自己卡组上面把3张卡作为这张卡的超量素材。那之后，这张卡作为超量素材中的怪兽数量的以下效果适用。●4只以下：这张卡的控制权移给对方。●5只以上：自己受到这张卡持有的超量素材数量×400伤害，自己场上的怪兽全部破坏。[真实缺陷/YGO402] e2误将SetCategory设为无关的CATEGORY_TODECK，遗漏了实际包含的CATEGORY_CONTROL、CATEGORY_DAMAGE、CATEGORY_DESTROY，应改为e2:SetCategory(CATEGORY_CONTROL+CATEGORY_DAMAGE+CATEGORY_DESTROY)。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0))
	e2:SetCategory(CATEGORY_TODECK)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_PHASE+PHASE_STANDBY)
	e2:SetCountLimit(1)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(s.atcon1)
	e2:SetTarget(s.attg)
	e2:SetOperation(s.atop)
	c:RegisterEffect(e2)
	-- ②：这张卡超量召唤的场合发动。从自己卡组上面把3张卡作为这张卡的超量素材。那之后，这张卡作为超量素材中的怪兽数量的以下效果适用。●4只以下：这张卡的控制权移给对方。●5只以上：自己受到这张卡持有的超量素材数量×400伤害，自己场上的怪兽全部破坏。[真实缺陷/YGO402] e3完全未调用SetCategory，遗漏CATEGORY_CONTROL+CATEGORY_DAMAGE+CATEGORY_DESTROY，影响依赖效果分类的连锁与检测判定。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0))
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCondition(s.atcon2)
	e3:SetTarget(s.attg)
	e3:SetOperation(s.atop)
	c:RegisterEffect(e3)
end
-- 免疫过滤函数：返回是否不受非自身（效果Owner与本卡不同）的效果影响。
function s.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end
-- e2发动条件函数：判定当前是否为自己的回合。
function s.atcon1(e,tp,eg,ep,ev,re,r,rp)
	-- 检查当前回合玩家是否等于效果发动者tp。
	return Duel.GetTurnPlayer()==tp
end
-- e3发动条件函数：判定这张卡是否以超量召唤方式特殊召唤。
function s.atcon2(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_XYZ)
end
-- e2/e3发动目标校验函数：发动时检查自身是否为超量怪兽。
function s.attg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsType(TYPE_XYZ) end
end
-- ②效果处理函数：将自己卡组最上方最多3张卡作为这张卡的超量素材；那之后中断效果，若超量素材中怪兽卡不足5只（4只以下）则将本卡控制权移给对方，否则（5只以上）给予自己超量素材数量×400点伤害并破坏自己场上全部怪兽。[真实缺陷/YGO402] 此函数调用了GetControl、Damage、Destroy，但对应e2误设CATEGORY_TODECK、e3漏设SetCategory，均未声明对应分类。
function s.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取自己卡组中的卡片数量，存入ld。
	local ld=Duel.GetMatchingGroupCount(aux.TRUE,tp,LOCATION_DECK,0,nil)
	if ld<1 then return end
	-- 取自己卡组最上方的min(ld,3)张卡组成卡片组g。
	local g=Duel.GetDecktopGroup(tp,math.min(ld,3))
	if c:IsRelateToEffect(e) then
		-- 禁用紧接其后的洗卡检测，确保从卡组顶端取卡后不触发洗切。
		Duel.DisableShuffleCheck()
		-- 将卡组顶端取出的卡片组g作为本卡的超量素材叠放。
		Duel.Overlay(c,g)
	end
	-- 中断当前效果处理，使后续控制权转移或伤害破坏与叠放素材视为不同时处理。
	Duel.BreakEffect()
	if c:GetOverlayGroup():FilterCount(Card.IsType,nil,TYPE_MONSTER)<5 then
		if not c:IsRelateToEffect(e) or c:IsFacedown() then return end
		-- 将本卡的控制权移给对方。[真实缺陷/YGO402] e2和e3的SetCategory均未包含CATEGORY_CONTROL（e2误设为CATEGORY_TODECK，e3未设置），导致依赖控制权转移分类的效果检测无法识别。
		Duel.GetControl(c,1-tp)
	else
		-- 给予自己这张卡当前持有的超量素材数量×400点的效果伤害。[真实缺陷/YGO402] e2和e3的SetCategory均未包含CATEGORY_DAMAGE，导致依赖伤害分类的效果检测（如能无效伤害效果的卡）无法识别。
		Duel.Damage(tp,c:GetOverlayCount()*400,REASON_EFFECT)
		-- 获取自己怪兽区域上的全部怪兽卡组成卡片组mg。
		local mg=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_MZONE,0,nil)
		-- 以效果破坏自己场上的全部怪兽mg。[真实缺陷/YGO402] e2和e3的SetCategory均未包含CATEGORY_DESTROY，导致依赖破坏分类的效果检测（如星尘龙等）无法识别。
		Duel.Destroy(mg,REASON_EFFECT)
	end
end
