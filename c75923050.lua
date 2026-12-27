--レアメタル・ヴァルキリー
-- 效果：
-- 「稀有金属女郎」＋「稀有金属战士」
-- 这张卡在给对方直接攻击的伤害计算时攻击力上升1000，上场上的这张卡可以和融合区的「稀有金属骑士」互换（这张卡特殊召唤的回合不可以互换。）
function c75923050.initial_effect(c)
	-- 记录本卡文本记载了卡名「稀有金属骑士」(1412158)，用于卡名关联检索与判定。
	aux.AddCodeList(c,1412158)
	c:EnableReviveLimit()
	-- 「稀有金属女郎」＋「稀有金属战士」（注册融合素材手续，可使用融合替代素材与融合召唤）。
	aux.AddFusionProcCode2(c,92421852,38916461,true,true)
	-- 这张卡在给对方直接攻击的伤害计算时攻击力上升1000。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(75923050,0))  --"攻击上升"
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetCode(EFFECT_UPDATE_ATTACK)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCondition(c75923050.atkcon)
	e1:SetValue(1000)
	c:RegisterEffect(e1)
	-- 场上的这张卡可以和融合区的「稀有金属骑士」互换（这张卡特殊召唤的回合不可以互换）。；【脚本缺陷/YGO402】SetCategory 漏写了 CATEGORY_TODECK。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(75923050,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCondition(c75923050.spcon)
	e2:SetTarget(c75923050.sptg)
	e2:SetOperation(c75923050.spop)
	c:RegisterEffect(e2)
end
-- 攻击力上升效果的条件函数：限定在伤害步骤/伤害计算时，自身为攻击怪兽且没有攻击对象（即直接攻击）时成立。
function c75923050.atkcon(e)
	-- 获取当前所处的决斗阶段。
	local ph=Duel.GetCurrentPhase()
	if not (ph==PHASE_DAMAGE or ph==PHASE_DAMAGE_CAL) then return false end
	-- 获取本次战斗进行攻击的怪兽。
	local a=Duel.GetAttacker()
	-- 获取本次战斗被攻击的目标怪兽（直接攻击时为 nil）。
	local d=Duel.GetAttackTarget()
	return a==e:GetHandler() and d==nil
end
-- 互换效果的发动条件函数：限制这张卡特殊召唤（或转移到当前位置）的回合不能发动。
function c75923050.spcon(e,tp,eg,ep,ev,re,r,rp)
	-- 比较这张卡转移到当前位置的回合ID与当前回合数是否不同（排除刚登场的当回合）。
	return e:GetHandler():GetTurnID()~=Duel.GetTurnCount()
end
-- 过滤函数：筛选额外卡组中卡号为「稀有金属骑士」(1412158)、可被特殊召唤且在自身离场腾出位置后有足够额外怪兽区/连接区空格的怪兽。
function c75923050.spfilter(c,e,tp,mc)
	-- 检查候选卡是否为「稀有金属骑士」(1412158)、可被当前效果特殊召唤，以及让自身离场后额外卡组特召空位是否大于0。
	return c:IsCode(1412158) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,mc,c)>0
end
-- 互换效果的目标检查与信息登记函数：检查自身可返回额外卡组且额外卡组存在满足条件的「稀有金属骑士」。
function c75923050.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToExtra()
		-- 并检查自己额外卡组是否存在至少1只满足 spfilter 的「稀有金属骑士」。
		and Duel.IsExistingMatchingCard(c75923050.spfilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,e:GetHandler()) end
	-- 设置操作信息：预计将这张卡本身返回额外卡组（登记 CATEGORY_TODECK，但 e2:SetCategory 漏写了该分类）。
	Duel.SetOperationInfo(0,CATEGORY_TODECK,e:GetHandler(),1,0,0)
	-- 设置操作信息：预计从自己额外卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- 互换效果结算函数：若自身与效果有联系且表侧表示，则将自身返回额外卡组后从额外卡组特殊召唤「稀有金属骑士」。
function c75923050.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		-- 从自己额外卡组获取第1只满足 spfilter 条件的「稀有金属骑士」。
		local tc=Duel.GetFirstMatchingCard(c75923050.spfilter,tp,LOCATION_EXTRA,0,nil,e,tp,c)
		-- 【真实脚本缺陷/YGO402】将自身返回额外卡组（并标记洗牌），成功后继续特殊召唤；尽管 sptg 已登记 CATEGORY_TODECK 的 SetOperationInfo，但 e2:SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_TODECK（应改为 CATEGORY_SPECIAL_SUMMON+CATEGORY_TODECK），导致依赖 SetCategory 判定回卡组效果的关联检测无法识别 e2。
		if tc and Duel.SendtoDeck(c,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)~=0 then
			-- 将取出的「稀有金属骑士」在自己场上表侧表示特殊召唤。
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
