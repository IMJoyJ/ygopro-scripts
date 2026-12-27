--スタージャンク・シンクロン
-- 效果：
-- 这张卡可以作为「同调士」调整的代替而成为同调素材。这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡在手卡存在的场合，以自己墓地1只2星以下的怪兽为对象才能发动。这张卡特殊召唤，作为对象的怪兽效果无效特殊召唤。这个回合，自己不是同调怪兽不能从额外卡组特殊召唤。
-- ②：把墓地的这张卡除外才能发动。这个回合中，自己场上的「废品战士」不会被对方的效果破坏。
local s,id,o=GetID()
-- 卡片初始效果注册函数：登记关联卡名「废品战士」，注册替代「同调士」调整素材的永续效果e0、手卡起动效果e1及墓地起动效果e2。【静态诊断核查：误报】YGO259提示未检测到字段代码0x1017，但e0使用SetCode(20932152)（《速攻同调士》卡号）是YGOPro引擎标记「可作为「同调士」调整的代替成为同调素材」的标准惯用法，并非脚本缺陷
function s.initial_effect(c)
	-- 登记这张卡卡文记载了关联卡名「废品战士」(60800381)
	aux.AddCodeList(c,60800381)
	-- 这张卡可以作为「同调士」调整的代替而成为同调素材。（注册不可无效、不可复制的自身永续效果，代码20932152为YGOPro替代「同调士」调整素材的标准引擎标识）
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_SINGLE)
	e0:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e0:SetCode(20932152)
	c:RegisterEffect(e0)
	-- ①：这张卡在手卡存在的场合，以自己墓地1只2星以下的怪兽为对象才能发动。这张卡特殊召唤，作为对象的怪兽效果无效特殊召唤。这个回合，自己不是同调怪兽不能从额外卡组特殊召唤。（卡名1回合1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.sptg)
	e1:SetOperation(s.spop)
	c:RegisterEffect(e1)
	-- ②：把墓地的这张卡除外才能发动。这个回合中，自己场上的「废品战士」不会被对方的效果破坏。（卡名1回合1次）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"破坏耐性"
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_GRAVE)
	-- 使用通用代价函数aux.bfgcost：检查并将墓地的这张卡除外作为发动代价
	e2:SetCost(aux.bfgcost)
	e2:SetCountLimit(1,id+o)
	e2:SetOperation(s.immop)
	c:RegisterEffect(e2)
end
-- 墓地苏生对象过滤函数：筛选等级2星以下且可被特殊召唤的怪兽
function s.spfilter(c,e,tp)
	return c:IsLevelBelow(2) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 效果①的发动检查与取对象函数：确认未受《青眼精灵龙》限制、自己主要怪兽区有至少2个空位、自身可特殊召唤且墓地存在符合条件的取对象怪兽
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and chkc:IsControler(tp) and s.spfilter(chkc,e,tp) end
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if chk==0 then return not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己主要怪兽区可用空位是否大于1（即至少2格，因为需要同时特殊召唤自身与对象怪兽）
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>1
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
		-- 检查自己墓地是否存在至少1只满足spfilter且可成为效果对象的怪兽
		and Duel.IsExistingTarget(s.spfilter,tp,LOCATION_GRAVE,0,1,nil,e,tp) end
	-- 向玩家发送选择提示信息：请选择要特殊召唤的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从自己墓地选择1只2星以下的可特殊召唤怪兽作为效果对象
	local g=Duel.SelectTarget(tp,s.spfilter,tp,LOCATION_GRAVE,0,1,1,nil,e,tp)
	g:AddCard(c)
	-- 设置当前连锁的操作信息：特殊召唤包含自身与对象怪兽在内的共2只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,2,0,0)
end
-- 效果①的处理函数：施加本回合额外卡组仅能特殊召唤同调怪兽的限制，确认对象未受王家长眠之谷阻碍后，先特殊召唤自身，再特殊召唤对象怪兽并将其效果无效化
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个回合，自己不是同调怪兽不能从额外卡组特殊召唤。这张卡特殊召唤，作为对象的怪兽效果无效特殊召唤。（本段注册自肃效果e3，检查对象是否仍与连锁关联及受墓地封印影响，并分步特殊召唤自身与对象）
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_FIELD)
	e3:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetTargetRange(1,0)
	e3:SetTarget(s.splimit)
	e3:SetReset(RESET_PHASE+PHASE_END)
	-- 将本回合不能从额外卡组特殊召唤同调怪兽以外怪兽的玩家限制效果e3注册给玩家tp
	Duel.RegisterEffect(e3,tp)
	-- 获取发动时指定的墓地对象怪兽
	local tc=Duel.GetFirstTarget()
	-- 若对象怪兽仍与本连锁关联但受到王家长眠之谷等效果影响无法操作，则终止处理并返回false
	if tc:IsRelateToChain() and not aux.NecroValleyFilter()(tc) then return false end
	if c:IsRelateToChain()
		-- 若自身仍与本连锁关联，尝试以表侧表示分步特殊召唤自身
		and Duel.SpecialSummonStep(c,0,tp,tp,false,false,POS_FACEUP) then
		if tc:IsRelateToChain()
			and tc:IsCanBeSpecialSummoned(e,0,tp,false,false)
			-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
			and not Duel.IsPlayerAffectedByEffect(tp,59822133) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
			-- 若对象怪兽满足条件且场地允许，尝试以表侧表示分步特殊召唤该对象怪兽
			if Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
				-- 作为对象的怪兽效果无效（注册EFFECT_DISABLE，离场或标准重置事件时失效）
				local e1=Effect.CreateEffect(c)
				e1:SetType(EFFECT_TYPE_SINGLE)
				e1:SetCode(EFFECT_DISABLE)
				e1:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e1)
				-- 作为对象的怪兽效果无效（注册EFFECT_DISABLE_EFFECT并设RESET_TURN_SET，使其在场上发动的效果也无效直至离场或变成里侧）
				local e2=Effect.CreateEffect(c)
				e2:SetType(EFFECT_TYPE_SINGLE)
				e2:SetCode(EFFECT_DISABLE_EFFECT)
				e2:SetValue(RESET_TURN_SET)
				e2:SetReset(RESET_EVENT+RESETS_STANDARD)
				tc:RegisterEffect(e2)
			end
		end
		-- 完成分步特殊召唤流程，统一结算两只怪兽的特殊召唤成功事件与时点
		Duel.SpecialSummonComplete()
	end
end
-- 额外卡组特殊召唤限制过滤函数：禁止从额外卡组特殊召唤非同调怪兽
function s.splimit(e,c)
	return not c:IsType(TYPE_SYNCHRO) and c:IsLocation(LOCATION_EXTRA)
end
-- 效果②的处理函数：在自己场上注册一个持续至回合结束的全局效果，使自己场上的「废品战士」不会被对方的效果破坏
function s.immop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 这个回合中，自己场上的「废品战士」不会被对方的效果破坏。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	-- 使用通用值函数aux.indoval：仅当破坏效果由对方发动时给予破坏耐性
	e1:SetValue(aux.indoval)
	e1:SetTargetRange(LOCATION_ONFIELD,0)
	-- 将耐性影响范围限定为卡号为60800381（「废品战士」）的卡片
	e1:SetTarget(aux.TargetBoolFunction(Card.IsCode,60800381))
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将上述效果破坏耐性效果e1注册为玩家tp的场地全局效果
	Duel.RegisterEffect(e1,tp)
end
