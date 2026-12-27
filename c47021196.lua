--U.A.プレイングマネージャー
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：自己对「超级运动员」怪兽的召唤·特殊召唤成功的场合才能发动。这张卡从手卡特殊召唤。
-- ②：这张卡特殊召唤成功的场合，可以从以下效果选择1个发动。
-- ●以场上1张卡为对象才能发动。那张卡破坏。
-- ●「超级运动员」怪兽以外的场上的全部表侧表示怪兽的效果直到回合结束时无效。
function c47021196.initial_effect(c)
	-- ①：自己对「超级运动员」怪兽的召唤·特殊召唤成功的场合才能发动。这张卡从手卡特殊召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(47021196,0))  --"这张卡从手卡特殊召唤"
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetProperty(EFFECT_FLAG_DELAY)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_HAND)
	e1:SetCountLimit(1,47021196)
	e1:SetCondition(c47021196.spcon)
	e1:SetTarget(c47021196.sptg)
	e1:SetOperation(c47021196.spop)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2)
	-- ②：这张卡特殊召唤成功的场合，可以从以下效果选择1个发动。●以场上1张卡为对象才能发动。那张卡破坏。●「超级运动员」怪兽以外的场上的全部表侧表示怪兽的效果直到回合结束时无效。
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetProperty(EFFECT_FLAG_DELAY)
	e3:SetCountLimit(1,47021197)
	e3:SetTarget(c47021196.target)
	e3:SetOperation(c47021196.operation)
	c:RegisterEffect(e3)
end
-- 定义触发过滤函数：判定卡片是否为表侧表示、属于「超级运动员」字段（0xb2）且由玩家tp召唤或特殊召唤
function c47021196.cfilter(c,tp)
	return c:IsFaceup() and c:IsSetCard(0xb2) and c:IsSummonPlayer(tp)
end
-- ①效果的发动条件：检查触发事件卡片组eg中是否存在满足cfilter条件的「超级运动员」怪兽
function c47021196.spcon(e,tp,eg,ep,ev,re,r,rp)
	return eg:IsExists(c47021196.cfilter,1,nil,tp)
end
-- ①效果的对象判定与信息登记：空选时检查自己怪兽区是否有空位且自身能否特殊召唤，并登记特殊召唤操作信息
function c47021196.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己主要怪兽区是否存在可用空位，且这张卡是否可以由自己以该效果正常特殊召唤
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 登记连锁操作信息：预计特殊召唤自身1只怪兽
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- ①效果的处理函数：若自己怪兽区仍有空位且这张卡仍与效果保持联系，则将其表侧表示特殊召唤到自己场上
function c47021196.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 再次检查自己主要怪兽区是否还有空位，若无空位则中止处理
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) then
		-- 将这张卡以表侧表示特殊召唤到自己场上
		Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- 定义无效化过滤函数：判定卡片是否为表侧表示且未被无效的效果怪兽，同时不属于「超级运动员」字段（0xb2）
function c47021196.negfilter(c)
	-- 结合aux.NegateMonsterFilter筛选可被无效效果的怪兽，并排除「超级运动员」怪兽（0xb2）
	return aux.NegateMonsterFilter(c) and not c:IsSetCard(0xb2)
end
-- ②效果的发动选择与目标设定：统计场上可破坏的卡组b1与可无效的非「超级运动员」怪兽组b2，允许玩家二选一；选0时设为取对象破坏效果，选1时设为不取对象全体无效效果
function c47021196.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsOnField() end
	-- 获取双方场上全部卡片，作为破坏选项（●以场上1张卡为对象才能发动。那张卡破坏。）的候选组
	local b1=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,nil)
	-- 获取双方怪兽区域满足negfilter条件的怪兽，作为无效选项的候选组
	local b2=Duel.GetMatchingGroup(c47021196.negfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
	if chk==0 then return #b1>0 or #b2>0 end
	local off=1
	local ops={}
	local opval={}
	if #b1>0 then
		ops[off]=aux.Stringid(47021196,1)  --"卡片破坏"
		opval[off]=0
		off=off+1
	end
	if #b2>0 then
		ops[off]=aux.Stringid(47021196,2)  --"效果无效"
		opval[off]=1
		off=off+1
	end
	-- 弹出选项菜单让玩家从可用选项中选择1个，并将返回值加1以对应opval索引表
	local op=Duel.SelectOption(tp,table.unpack(ops))+1
	local sel=opval[op]
	e:SetLabel(sel)
	if sel==0 then
		e:SetCategory(CATEGORY_DESTROY)
		e:SetProperty(EFFECT_FLAG_DELAY+EFFECT_FLAG_CARD_TARGET)
		-- 向玩家发送选择提示，提示选择要破坏的卡
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)  --"请选择要破坏的卡"
		-- 让玩家从双方场上选择1张卡作为本效果的破坏对象
		local g=Duel.SelectTarget(tp,aux.TRUE,tp,LOCATION_ONFIELD,LOCATION_ONFIELD,1,1,nil)
		-- 登记连锁操作信息：预计破坏所选的1张对象卡
		Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
	else
		e:SetCategory(CATEGORY_DISABLE)
		e:SetProperty(EFFECT_FLAG_DELAY)
	end
end
-- ②效果的处理函数：根据e:GetLabel()记录的选项，分别执行破坏对象卡或将双方场上满足negfilter条件的表侧表示怪兽效果直到回合结束时无效
function c47021196.operation(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 then
		-- 获取发动时指定的破坏对象卡
		local tc=Duel.GetFirstTarget()
		if tc:IsRelateToEffect(e) then
			-- 以效果原因破坏该对象卡
			Duel.Destroy(tc,REASON_EFFECT)
		end
	else
		local c=e:GetHandler()
		-- 效果处理时重新获取双方怪兽区域满足negfilter条件的非「超级运动员」怪兽组
		local b2=Duel.GetMatchingGroup(c47021196.negfilter,tp,LOCATION_MZONE,LOCATION_MZONE,nil)
		local nc=b2:GetFirst()
		while nc do
			-- 赋予目标怪兽EFFECT_DISABLE效果，直到回合结束时或离场/变里侧时无效其场上效果（对应「效果直到回合结束时无效。」）
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_DISABLE)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			nc:RegisterEffect(e1)
			-- 赋予目标怪兽EFFECT_DISABLE_EFFECT效果，直到回合结束时无效其发动的效果（【真缺陷/YGO307】此处缺少e2:SetValue(RESET_TURN_SET)，见id=26说明）
			local e2=Effect.CreateEffect(c)
			e2:SetType(EFFECT_TYPE_SINGLE)
			-- 【真缺陷/YGO307】e2未设置e2:SetValue(RESET_TURN_SET)。经核查ocgcore processor.cpp，怪兽发动效果时会生成EFFECT_DISABLE_CHAIN并把reset_flag设为RESET_CHAIN|RESET_EVENT|deffect->get_value()；缺少RESET_TURN_SET会导致该怪兽在连锁自身效果时被变为里侧表示（如月之书）后，已发动的效果仍被错误无效。应在e2:SetCode(EFFECT_DISABLE_EFFECT)后补充e2:SetValue(RESET_TURN_SET)。
			e2:SetCode(EFFECT_DISABLE_EFFECT)
			e2:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			nc:RegisterEffect(e2)
			nc=b2:GetNext()
		end
	end
end
