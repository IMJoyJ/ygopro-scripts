--蕾禍大輪首狩舞
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：以最多有自己场上的昆虫族·植物族·爬虫类族连接怪兽的种族种类数量的对方场上的卡为对象才能发动。那些卡破坏。
-- ②：这个回合没有送去墓地的这张卡在墓地存在的状态，自己场上的表侧表示的昆虫族·植物族·爬虫类族怪兽被战斗·效果破坏的场合，把这张卡除外，以对方场上1只怪兽为对象才能发动。那只怪兽破坏。
local s,id,o=GetID()
-- 注册卡片的①发动效果（自由时点取对象破坏对方场上卡片）与②墓地诱发效果（除外自身取对象破坏对方场上1只怪兽）。
function s.initial_effect(c)
	-- 这个卡名的①②的效果1回合各能使用1次。①：以最多有自己场上的昆虫族·植物族·爬虫类族连接怪兽的种族种类数量的对方场上的卡为对象才能发动。那些卡破坏。（注意：e1遗漏了e1:SetCategory(CATEGORY_DESTROY)，详见第15条注释）
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER+TIMING_END_PHASE)
	e1:SetCountLimit(1,id)
	e1:SetTarget(s.destg)
	e1:SetOperation(s.desop)
	c:RegisterEffect(e1)
	-- 这个卡名的①②的效果1回合各能使用1次。②：这个回合没有送去墓地的这张卡在墓地存在的状态，自己场上的表侧表示的昆虫族·植物族·爬虫类族怪兽被战斗·效果破坏的场合，把这张卡除外，以对方场上1只怪兽为对象才能发动。那只怪兽破坏。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"怪兽破坏"
	e2:SetCategory(CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_DESTROYED)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET+EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
	e2:SetCountLimit(1,id+o)
	e2:SetCondition(s.descon2)
	-- 使用aux.bfgcost作为②效果的发动代价：检查并把墓地的这张卡除外。
	e2:SetCost(aux.bfgcost)
	e2:SetTarget(s.destg2)
	e2:SetOperation(s.desop2)
	c:RegisterEffect(e2)
end
-- 己方条件怪兽过滤函数：检查是否为表侧表示的昆虫族·植物族·爬虫类族连接怪兽。
function s.cfilter(c)
	return c:IsFaceup() and c:IsRace(RACE_INSECT+RACE_PLANT+RACE_REPTILE) and c:IsType(TYPE_LINK)
end
-- ①效果的对象检查与目标函数：校验转移对象合法性，并检查己方是否有符合条件的连接怪兽及对方场上是否存在可作为对象的卡。
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() and chkc:IsControler(1-tp) end
	-- 检查己方怪兽区是否存在至少1只表侧表示的昆虫族·植物族·爬虫类族连接怪兽。
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil)
		-- 检查对方场上是否存在至少1张可作为对象的卡。
		and Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_ONFIELD,1,nil) end
	-- 获取己方怪兽区全部表侧表示的昆虫族·植物族·爬虫类族连接怪兽组。
	local g=Duel.GetMatchingGroup(s.cfilter,tp,LOCATION_MZONE,0,nil)
	local gc=g:GetClassCount(Card.GetRace)
	-- 向己方玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让己方从对方场上选择1张至种族种类数量（gc）的卡并设为当前连锁的对象。
	local sg=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_ONFIELD,1,gc,nil)
	-- 设置破坏已选对象卡的操作信息（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,sg,sg:GetCount(),0,0)
end
-- ①效果的处理函数：筛选仍与效果保持联系的对象卡，若存在则全部以效果原因破坏。
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁的对象卡片组，并过滤保留仍与本效果保持联系的卡片。
	local tg=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	if tg:GetCount()>0 then
		-- 【脚本缺陷/YGO402】将筛选后的对象卡以效果原因破坏；但发动型效果e1在注册时完全遗漏了e1:SetCategory(CATEGORY_DESTROY)（尽管destg中已设置CATEGORY_DESTROY的操作信息，且同卡e2已正确设置）。影响：依赖Effect.IsHasCategory(CATEGORY_DESTROY)的分类判定或AI检索无法识别e1为破坏效果。正确写法：在e1初始化中补上e1:SetCategory(CATEGORY_DESTROY)。
		Duel.Destroy(tg,REASON_EFFECT)
	end
end
-- ②效果的被破坏怪兽过滤函数：检查原本表侧表示、原本由己方控制、原本位于怪兽区且原种族为昆虫族·植物族·爬虫类族并被战斗或效果破坏的怪兽。
function s.cfilter2(c,tp)
	return c:IsPreviousPosition(POS_FACEUP) and c:IsPreviousControler(tp) and c:IsPreviousLocation(LOCATION_MZONE)
		and bit.band(c:GetPreviousRaceOnField(),RACE_INSECT+RACE_PLANT+RACE_REPTILE)~=0
		and c:IsReason(REASON_BATTLE+REASON_EFFECT)
end
-- ②效果的发动条件函数：要求非送墓当回合（aux.exccon），事件组eg存在满足cfilter2的怪兽且不包含自身。
function s.descon2(e,tp,eg,ep,ev,re,r,rp)
	-- 检查本卡满足非送墓回合在墓地条件（aux.exccon）、存在己方特定种族表侧怪兽被战破/效破，且本卡不在同一被破坏事件组eg内。
	return aux.exccon(e) and eg:IsExists(s.cfilter2,1,nil,tp) and not eg:IsContains(e:GetHandler())
end
-- ②效果的对象检查与目标函数：校验转移对象合法性，选择对方怪兽区1只怪兽作为破坏对象并设置操作信息。
function s.destg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) end
	-- 检查对方怪兽区是否存在至少1只可作为对象的怪兽。
	if chk==0 then return Duel.IsExistingTarget(aux.TRUE,tp,0,LOCATION_MZONE,1,nil) end
	-- 向己方玩家发送选择提示信息：“请选择要破坏的卡”。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
	-- 让己方从对方怪兽区选择1只怪兽并设为当前连锁的对象。
	local g=Duel.SelectTarget(tp,aux.TRUE,tp,0,LOCATION_MZONE,1,1,nil)
	-- 设置破坏该对象怪兽的操作信息（CATEGORY_DESTROY）。
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
end
-- ②效果的处理函数：若目标怪兽仍与效果保持联系，则将其以效果原因破坏。
function s.desop2(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动②效果时指定的对方场上怪兽对象。
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将该对象怪兽以效果原因破坏。
		Duel.Destroy(tc,REASON_EFFECT)
	end
end
