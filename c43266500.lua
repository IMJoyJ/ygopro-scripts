--太陽神の支配
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：场上有「拉之翼神龙」怪兽存在的场合才能发动。以下效果各适用。
-- ●从自己以及对方的墓地把怪兽各1只在自己场上特殊召唤。
-- ●场上有「拉之翼神龙」存在的场合，得到对方场上的全部怪兽的控制权。
-- ②：把墓地的这张卡除外，把自己场上1只「拉之翼神龙」怪兽解放才能发动。自己基本分回复那只怪兽的攻击力的数值。
local s,id,o=GetID()
-- 注册卡片「太阳神的支配」的初始效果：声明卡名记述「拉之翼神龙」(10000010)，并注册①效果（场上存在「拉之翼神龙」怪兽时发动，依次适用从双方墓地各特招1只怪兽到自己场上，以及若场上有「拉之翼神龙」则夺取对方全场怪兽控制权）和②效果（二速除外墓地这张卡并解放自己场上1只「拉之翼神龙」怪兽，回复其攻击力数值的基本分）。
function s.initial_effect(c)
	-- 在卡片上记录「拉之翼神龙」(10000010) 的卡名记述信息。
	aux.AddCodeList(c,10000010)
	-- 这个卡名的①②的效果1回合各能使用1次。①：场上有「拉之翼神龙」怪兽存在的场合才能发动。以下效果各适用。●从自己以及对方的墓地把怪兽各1只在自己场上特殊召唤。●场上有「拉之翼神龙」存在的场合，得到对方场上的全部怪兽的控制权。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"发动效果"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_CONTROL+CATEGORY_GRAVE_SPSUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：把墓地的这张卡除外，把自己场上1只「拉之翼神龙」怪兽解放才能发动。自己基本分回复那只怪兽的攻击力的数值。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"回复效果"
	e2:SetCategory(CATEGORY_RECOVER)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e2:SetCountLimit(1,id+o)
	e2:SetCost(s.reccost)
	e2:SetTarget(s.rectg)
	e2:SetOperation(s.recop)
	c:RegisterEffect(e2)
end
-- ①效果的场上怪兽检测过滤函数：筛选表侧表示且卡名含有「拉之翼神龙」的怪兽。
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(0x1f0)
end
-- ①效果的发动条件函数：检查双方怪兽区域是否存在表侧表示的「拉之翼神龙」怪兽。
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	-- 判断双方怪兽区域是否存在至少1只表侧表示的「拉之翼神龙」怪兽。
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil)
end
-- ①效果的苏生过滤函数：筛选可以表侧表示特殊召唤到自己场上的怪兽。
function s.spfilter(c,e,tp)
	return c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)
end
-- ①效果的「拉之翼神龙」检测过滤函数：筛选表侧表示且卡名为「拉之翼神龙」(10000010) 的卡。
function s.cfilter2(c)
	return c:IsFaceup() and c:IsCode(10000010)
end
-- ①效果的目标检测与信息设置函数：分别检查“双方墓地各1只怪兽特招”和“场上有「拉之翼神龙」时夺取对方全场怪兽控制权”两个子效果能否适用，满足其一即可发动，并登记相应操作信息。
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取自己与对方墓地中所有可被特殊召唤到自己场上的怪兽卡片组。
	local sg=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
	-- 获取对方怪兽区域中所有可以改变控制权的怪兽卡片组。
	local mg=Duel.GetMatchingGroup(s.cnfilter,tp,0,LOCATION_MZONE,nil)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	local b1=not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查自己怪兽区域是否有至少2个可用空格，以便同时特殊召唤2只怪兽。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=2
		and sg:GetClassCount(Card.GetControler)>=2
	-- 检查双方场上是否存在表侧表示的「拉之翼神龙」(10000010)。
	local b2=Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil)
		 and mg:GetCount()>0
	if chk==0 then
		return b1 or b2
	end
	if b1 then
		-- 若满足苏生分支条件，登记从双方墓地各特殊召唤1只怪兽（共2只）的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,PLAYER_ALL,LOCATION_GRAVE)
	end
	if b2 then
		-- 若满足夺取控制权分支条件，登记改变对方场上全部可夺取怪兽控制权的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_CONTROL,mg,mg:GetCount(),0,0)
	end
end
-- 子集校验函数：检查选出的怪兽是否来自2位不同的控制者（即自己墓地与对方墓地各1只）。
function s.cgheck(c)
	return c:GetClassCount(Card.GetControler)==2
end
-- 控制权过滤函数：检查对方怪兽是否可以改变控制权。
function s.cnfilter(c)
	return c:IsControlerCanBeChanged(true)
end
-- ①效果的处理函数（苏生分支）：在不受「青眼精灵龙」(59822133) 禁止同时特殊召唤2只以上效果影响且自己怪兽区有至少2个空位时，从不受「王家长眠之谷」影响的双方墓地怪兽中选择双方墓地各1只同时特殊召唤到自己场上。
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local res=false
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if not Duel.IsPlayerAffectedByEffect(tp,59822133)
		-- 检查效果处理时自己怪兽区域是否仍有至少2个可用空格。
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 then
		-- 获取双方墓地中不受「王家长眠之谷」影响且可以特殊召唤的怪兽卡片组。
		local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(s.spfilter),tp,LOCATION_GRAVE,LOCATION_GRAVE,nil,e,tp)
		if g:CheckSubGroup(s.cgheck,2,2) then
			-- 向自己发送选择提示，提示选择要特殊召唤的卡。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
			local sg=g:SelectSubGroup(tp,s.cgheck,false,2,2)
			-- 确认选出了2只怪兽并同时以表侧表示特殊召唤到自己场上。
			if sg:GetCount()>1 and Duel.SpecialSummon(sg,0,tp,tp,false,false,POS_FACEUP)~=0 then
				res=true
			end
		end
	end
	-- 检查效果处理时双方场上是否存在表侧表示的「拉之翼神龙」(10000010)。
	if Duel.IsExistingMatchingCard(s.cfilter2,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,nil) then
		if res then
			-- 若前面成功进行了特殊召唤，则插入效果处理中断，使特殊召唤与后续夺取控制权视为不同时处理。
			Duel.BreakEffect()
		end
		-- 获取对方怪兽区域中所有可以改变控制权的怪兽卡片组。
		local g=Duel.GetMatchingGroup(s.cnfilter,tp,0,LOCATION_MZONE,nil)
		-- 得到对方场上所有可改变控制权的怪兽的控制权。
		Duel.GetControl(g,tp)
	end
end
-- ②效果的解放过滤函数：筛选卡名含有「拉之翼神龙」且攻击力大于0的怪兽。
function s.recfilter(c)
	return c:IsSetCard(0x1f0) and c:GetAttack()>0
end
-- ②效果的发动代价函数：检查墓地自身可除外且场上有可解放的攻击力大于0的「拉之翼神龙」怪兽后，除外自身并选择解放其中1只怪兽，同时将该怪兽的攻击力通过Label传递给目标函数。
function s.reccost(e,tp,eg,ep,ev,re,r,rp,chk)
	e:SetLabel(100,0)
	local c=e:GetHandler()
	-- 发动代价检查：确认自身可从墓地作为代价除外，且自己场上存在至少1只可解放的攻击力大于0的「拉之翼神龙」怪兽。
	if chk==0 then return aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk) and Duel.CheckReleaseGroup(tp,s.recfilter,1,nil) end
	-- 将墓地的这张卡作为发动代价表侧除外。
	aux.bfgcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 向自己发送选择提示，提示选择要解放的卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_RELEASE)  --"请选择要解放的卡"
	-- 从自己场上选择1只可解放的攻击力大于0的「拉之翼神龙」怪兽。
	local g=Duel.SelectReleaseGroup(tp,s.recfilter,1,1,nil)
	e:SetLabel(100,g:GetFirst():GetAttack())
	-- 将选中的怪兽作为发动代价解放。
	Duel.Release(g,REASON_COST)
end
-- ②效果的目标检测与信息设置函数：确认代价阶段已记录攻击力后，将自己设为对象玩家、将被解放怪兽的攻击力设为对象参数，并登记基本分回复的操作信息。
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
	local label,rec=e:GetLabel()
	if chk==0 then
		e:SetLabel(0,0)
		if label~=100 then return false end
		return true
	end
	e:SetLabel(0,0)
	-- 将当前连锁的对象玩家设置为自己。
	Duel.SetTargetPlayer(tp)
	-- 将当前连锁的对象参数设置为被解放怪兽的攻击力数值。
	Duel.SetTargetParam(rec)
	-- 登记操作信息：使自己回复相当于对象参数数值的基本分。
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,rec)
end
-- ②效果的处理函数：读取连锁记录的对象玩家与回复数值，使自己回复该数值的基本分。
function s.recop(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁信息中获取对象玩家与要回复的数值（被解放怪兽的攻击力）。
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	-- 以效果使目标玩家（自己）回复对应攻击力数值的基本分。
	Duel.Recover(p,d,REASON_EFFECT)
end
