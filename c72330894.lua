--王神鳥シムルグ
-- 效果：
-- 包含鸟兽族怪兽的怪兽2只以上
-- 这个卡名的③的效果1回合只能使用1次。这张卡不能作为连接素材。
-- ①：这张卡以及这张卡所连接区的鸟兽族怪兽不会成为对方的效果的对象。
-- ②：这张卡被战斗破坏的场合，可以作为代替把自己场上1张「斯摩夫」卡破坏。
-- ③：自己·对方的结束阶段才能发动。把持有没有使用的自己·对方的魔法与陷阱区域数量以下的等级的1只鸟兽族怪兽从手卡·卡组特殊召唤。
function c72330894.initial_effect(c)
	c:EnableReviveLimit()
	-- 包含鸟兽族怪兽的怪兽2只以上
	aux.AddLinkProcedure(c,nil,2,3,c72330894.lcheck)
	-- 这张卡不能作为连接素材。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
	e1:SetCode(EFFECT_CANNOT_BE_LINK_MATERIAL)
	e1:SetValue(1)
	c:RegisterEffect(e1)
	-- ①：这张卡以及这张卡所连接区的鸟兽族怪兽不会成为对方的效果的对象。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_CANNOT_BE_EFFECT_TARGET)
	e2:SetProperty(EFFECT_FLAG_IGNORE_IMMUNE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	e2:SetTarget(c72330894.etlimit)
	-- 设置过滤值aux.tgoval，仅允许控制者自身的效果取对象，即对方不能以此为对象。
	e2:SetValue(aux.tgoval)
	c:RegisterEffect(e2)
	-- ②：这张卡被战斗破坏的场合，可以作为代替把自己场上1张「斯摩夫」卡破坏。【脚本缺陷/YGO332】第29行e3设置了SetRange但缺少EFFECT_FLAG_SINGLE_RANGE。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_DESTROY_REPLACE)
	-- 【真实脚本缺陷/YGO332】e3为EFFECT_TYPE_CONTINUOUS+EFFECT_TYPE_SINGLE单卡代替破坏效果，设置了SetRange(LOCATION_MZONE)却未设置EFFECT_FLAG_SINGLE_RANGE。据ocgcore/effect.cpp第64-68行源码，缺少该标志时引擎会跳过in_range(phandler)范围校验及表侧/生效状态校验，使SetRange失效；若此卡处于非怪兽区或非表侧状态仍可能误适用代破效果。应补充e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)。
	e3:SetRange(LOCATION_MZONE)
	e3:SetTarget(c72330894.desreptg)
	e3:SetOperation(c72330894.desrepop)
	c:RegisterEffect(e3)
	-- ③：自己·对方的结束阶段才能发动。把持有没有使用的自己·对方的魔法与陷阱区域数量以下的等级的1只鸟兽族怪兽从手卡·卡组特殊召唤。
	local e4=Effect.CreateEffect(c)
	e4:SetDescription(aux.Stringid(72330894,0))
	e4:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e4:SetCode(EVENT_PHASE+PHASE_END)
	e4:SetRange(LOCATION_MZONE)
	e4:SetCountLimit(1,72330894)
	e4:SetTarget(c72330894.sptg)
	e4:SetOperation(c72330894.spop)
	c:RegisterEffect(e4)
end
-- 连接素材整体检查函数：素材组中至少存在1只连接种族为鸟兽族的怪兽。
function c72330894.lcheck(g,lc)
	return g:IsExists(Card.IsLinkRace,1,nil,RACE_WINDBEAST)
end
-- 取对象保护的目标函数：覆盖这张卡自身，以及位于这张卡所连接区内的表侧表示鸟兽族怪兽。
function c72330894.etlimit(e,c)
	return c==e:GetHandler() or (c:IsFaceup() and c:IsRace(RACE_WINDBEAST) and e:GetHandler():GetLinkedGroup():IsContains(c))
end
-- 代替破坏卡片的过滤函数：表侧表示、卡名含「斯摩夫」、可被该效果破坏且未处于预定破坏或战斗破坏状态。
function c72330894.desfilter(c,e)
	return c:IsFaceup() and c:IsSetCard(0x12d) and c:IsDestructable(e)
		and not c:IsStatus(STATUS_DESTROY_CONFIRMED+STATUS_BATTLE_DESTROYED)
end
-- ②效果的代替破坏判定与选择函数。
function c72330894.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsReason(REASON_BATTLE) and not c:IsReason(REASON_REPLACE)
		-- 检查己方场上是否存在至少1张满足条件的「斯摩夫」卡可用于代替破坏。
		and Duel.IsExistingMatchingCard(c72330894.desfilter,tp,LOCATION_ONFIELD,0,1,nil,e) end
	-- 询问控制者是否适用代替破坏效果。
	if Duel.SelectEffectYesNo(tp,c,96) then
		-- 向控制者发送选择代替破坏卡片的提示信息。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)  --"请选择要代替破坏的卡"
		-- 从己方场上选择1张满足条件的「斯摩夫」卡。
		local g=Duel.SelectMatchingCard(tp,c72330894.desfilter,tp,LOCATION_ONFIELD,0,1,1,nil,e)
		e:SetLabelObject(g:GetFirst())
		g:GetFirst():SetStatus(STATUS_DESTROY_CONFIRMED,true)
		return true
	else return false end
end
-- ②效果的代替破坏执行函数。
function c72330894.desrepop(e,tp,eg,ep,ev,re,r,rp)
	-- 提示双方「王神鸟 斯摩夫」的效果适用。
	Duel.Hint(HINT_CARD,0,72330894)
	local tc=e:GetLabelObject()
	tc:SetStatus(STATUS_DESTROY_CONFIRMED,false)
	-- 以效果及代替破坏原因破坏此前选中的「斯摩夫」卡。
	Duel.Destroy(tc,REASON_EFFECT+REASON_REPLACE)
end
-- ③效果特殊召唤怪兽的过滤函数：鸟兽族、等级不超过lv且可被此效果特殊召唤。
function c72330894.spfilter(c,e,tp,lv)
	return c:IsRace(RACE_WINDBEAST) and c:IsLevelBelow(lv) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 魔陷区计数过滤函数：仅统计序号小于5的主要魔法与陷阱区域（不含场地区域）。
function c72330894.seqfilter(c)
	return c:GetSequence()<5
end
-- 计算双方未使用的魔法与陷阱区域总数函数。
function c72330894.getct()
	-- 用双方共10个主要魔陷区减去已被占用的数量，得到未使用的魔陷区数量。
	return 5*2-Duel.GetMatchingGroupCount(c72330894.seqfilter,0,LOCATION_SZONE,LOCATION_SZONE,nil)
end
-- ③效果的目标检查函数。
function c72330894.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then
		local ct=c72330894.getct()
		-- 检查未使用魔陷区数量大于0且己方主要怪兽区有空位。
		return ct>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
			-- 检查己方手卡·卡组中是否存在符合等级条件的鸟兽族怪兽可供特殊召唤。
			and Duel.IsExistingMatchingCard(c72330894.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,nil,e,tp,ct)
	end
	-- 设置当前连锁的操作信息：从己方手卡·卡组特殊召唤1只怪兽。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_HAND+LOCATION_DECK)
end
-- ③效果的处理函数。
function c72330894.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 若己方主要怪兽区已无空位，则直接结束处理。
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local ct=c72330894.getct()
	-- 向己方玩家发送选择特殊召唤怪兽的提示信息。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从己方手卡·卡组选择1只满足等级条件的鸟兽族怪兽。
	local g=Duel.SelectMatchingCard(tp,c72330894.spfilter,tp,LOCATION_HAND+LOCATION_DECK,0,1,1,nil,e,tp,ct)
	if g:GetCount()>0 then
		-- 以表侧表示将选中的怪兽特殊召唤到己方场上。
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end
