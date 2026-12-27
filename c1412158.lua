--レアメタル・ナイト
-- 效果：
-- 「稀有金属女郎」＋「稀有金属战士」
-- 这张卡在对怪兽的战斗伤害计算时，攻击力上升1000，在场上的这张卡可以和融合区的「稀有金属女武神」互换（这张卡特殊召唤的回合不可以互换。）
function c1412158.initial_effect(c)
	-- 声明本卡效果文本中记载了「稀有金属女武神」(75923050)的卡名
	aux.AddCodeList(c,75923050)
	c:EnableReviveLimit()
	-- 设置融合召唤手续：「稀有金属女郎」(92421852)＋「稀有金属战士」(38916461)，允许使用融合替代素材与简易融合等规则
	aux.AddFusionProcCode2(c,92421852,38916461,true,true)
	-- 这张卡在对怪兽的战斗伤害计算时，攻击力上升1000。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(1412158,0))  --"攻击上升"
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c1412158.atkcon)
	e1:SetValue(1000)
	c:RegisterEffect(e1)
	-- 在场上的这张卡可以和融合区的「稀有金属女武神」互换（这张卡特殊召唤的回合不可以互换。）【真实脚本缺陷/YGO402】第20行e2:SetCategory仅设置了CATEGORY_SPECIAL_SUMMON，漏写了CATEGORY_TODECK（与sptg第44行SetOperationInfo及spop第51行Duel.SendtoDeck不一致）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(1412158,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c1412158.spcon)
	e2:SetTarget(c1412158.sptg)
	e2:SetOperation(c1412158.spop)
	c:RegisterEffect(e2)
end
-- 攻击力上升的生效条件：当前处于伤害步骤或伤害计算时，且本卡作为攻击怪兽正攻击对方怪兽（存在攻击对象）
function c1412158.atkcon(e)
	-- 获取当前的决斗阶段
	local ph=Duel.GetCurrentPhase()
	if not (ph==PHASE_DAMAGE or ph==PHASE_DAMAGE_CAL) then return false end
	-- 获取本次战斗的攻击怪兽
	local a=Duel.GetAttacker()
	-- 获取本次战斗的攻击对象怪兽
	local d=Duel.GetAttackTarget()
	return a==e:GetHandler() and d~=nil
end
-- 互换效果的发动条件：检查本卡进入当前位置（场上）的回合不是当前回合（特殊召唤的回合不能发动）
function c1412158.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 比较本卡转移到场上的回合ID与当前回合数是否不同
	return e:GetHandler():GetTurnID()~=Duel.GetTurnCount()
end
-- 特殊召唤对象过滤函数：检查额外卡组中是否存在卡号为75923050（「稀有金属女武神」）、可被特殊召唤且在自身离场后有可用额外怪兽/主要怪兽格子的怪兽
function c1412158.spfilter(c,e,tp,mc)
	-- 校验卡片是否为「稀有金属女武神」、能否以该效果特殊召唤，以及本卡离场后是否有足够格子从额外卡组特召
	return c:IsCode(75923050) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 互换效果的发动条件校验：确认本卡自身能返回额外卡组，且额外卡组中存在可互换特殊召唤的「稀有金属女武神」
function c1412158.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToExtra()
		-- 检查额外卡组中是否存在满足c1412158.spfilter条件的「稀有金属女武神」
		and Duel.IsExistingMatchingCard(c1412158.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,e:GetHandler()) end
	-- 设置当前连锁的操作信息：预计将本卡自身（1张）返回额外卡组（CATEGORY_TODECK）
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
	-- 设置当前连锁的操作信息：预计从自己额外卡组特殊召唤1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 互换效果的处理函数：若本卡仍与本效果联系且表侧表示，则从额外卡组找出「稀有金属女武神」，先将本卡返回额外卡组，成功后将其特殊召唤
function c1412158.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 获取额外卡组中第一张满足互换条件的「稀有金属女武神」
		local tc=Duel.GetFirstMatchingCard(c1412158.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp,c)
		-- 若存在可特召的「稀有金属女武神」，先以效果将本卡自身返回额外卡组（洗切）并检查是否成功。【真实脚本缺陷/YGO402】此处调用Duel.SendtoDeck且sptg第44行登记了CATEGORY_TODECK，但第20行e2:SetCategory未包含CATEGORY_TODECK，会导致依赖分类检测的效果或AI无法识别回卡组属性，应补为CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON（或CATEGORY_TOEXTRA+CATEGORY_SPECIAL_SUMMON）
		if tc and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
			-- 将取出的「稀有金属女武神」以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
