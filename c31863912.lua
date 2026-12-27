--出目出し
-- 效果：
-- 对方对怪兽的特殊召唤成功时，掷1次骰子。出现的数目和那特殊召唤的怪兽的等级相同的场合，那怪兽回到持有者手卡。
function c31863912.initial_effect(c)
	-- 对方对怪兽的特殊召唤成功时，掷1次骰子。出现的数目和那特殊召唤的怪兽的等级相同的场合，那怪兽回到持有者手卡。
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_DICE+CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetHintTiming(0,TIMING_SPSUMMON)
	e1:SetTarget(c31863912.target1)
	e1:SetOperation(c31863912.operation)
	c:RegisterEffect(e1)
	-- 对方对怪兽的特殊召唤成功时，掷1次骰子。出现的数目和那特殊召唤的怪兽的等级相同的场合，那怪兽回到持有者手卡。（真缺陷：第15行误写为e1:SetCategory，导致e2未设置CATEGORY_DICE与CATEGORY_TOHAND）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(31863912,0))  --"投掷骰子"
	-- 【真缺陷/YGO324】复制粘贴漏改变量名，在e1已完成RegisterEffect注册后又重复调用e1:SetCategory，应改为e2:SetCategory(CATEGORY_DICE+CATEGORY_TOHAND)；该错误直接连锁引发e2缺失CATEGORY_DICE（YGO316）与CATEGORY_TOHAND（YGO402），导致检测骰子或回手分类的效果无法正确识别e2。
	e1:SetCategory(CATEGORY_DICE+CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetRange(LOCATION_SZONE)
	e2:SetTarget(c31863912.target2)
	e2:SetOperation(c31863912.operation)
	e2:SetLabel(1)
	c:RegisterEffect(e2)
end
-- 筛选表侧表示且由指定玩家sp特殊召唤的怪兽。
function c31863912.cfilter(c,sp)
	return c:IsFaceup() and c:IsSummonPlayer(sp)
end
-- 永续陷阱卡片发动时的target函数：始终允许空发；若当前正处于对方怪兽特殊召唤成功时点则同时适用效果。
function c31863912.target1(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	-- 检查当前是否处于EVENT_SPSUMMON_SUCCESS（特殊召唤成功）时点，并获取触发该时点的怪兽组teg及相关信息。
	local res,teg,tep,tev,tre,tr,trp=Duel.CheckEvent(EVENT_SPSUMMON_SUCCESS,true)
	if res and teg:IsExists(c31863912.cfilter,1,nil,1-tp) then
		e:SetLabel(1)
		-- 将此次特殊召唤成功的怪兽组teg设为当前连锁的广义对象（不取对象），以便处理时用IsRelateToEffect核对。
		Duel.SetTargetCard(teg)
		-- 向引擎声明本次连锁包含投掷1次骰子的操作信息。
		Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
	else
		e:SetLabel(0)
	end
end
-- 永续陷阱在场时触发的诱发必发效果e2的target函数：当有对方怪兽特殊召唤成功时强制触发。
function c31863912.target2(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return eg:IsExists(c31863912.cfilter,1,nil,1-tp) end
	-- 将此次特殊召唤成功的怪兽组eg设为当前连锁的广义对象（不取对象），以便处理时用IsRelateToEffect核对。
	Duel.SetTargetCard(eg)
	-- 向引擎声明本次连锁包含投掷1次骰子的操作信息。
	Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
end
-- 筛选表侧表示、由指定玩家sp特殊召唤、等级与骰子出目lv相同、能回到手卡且仍与效果e保持联系的怪兽。
function c31863912.filter(c,sp,e,lv)
	return c:IsFaceup() and c:IsSummonPlayer(sp) and c:IsLevel(lv) and c:IsAbleToHand() and c:IsRelateToEffect(e)
end
-- 效果处理函数（e1与e2共用）：确认需执行效果且本卡仍在场后掷骰子，将等级等于出目的目标怪兽回到持有者手卡。
function c31863912.operation(e,tp,eg,ep,ev,re,r,rp)
	if e:GetLabel()==0 or not e:GetHandler():IsRelateToEffect(e) then return end
	-- 由效果发动者tp投掷1次骰子，结果保存在dc中。
	local dc=Duel.TossDice(tp,1)
	-- 从连锁对象卡中筛选出仍与效果关联、由对方特殊召唤、表侧表示、等级等于dc且可回手的怪兽组g。
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(c31863912.filter,nil,1-tp,e,dc)
	if g:GetCount()>0 then
		-- 若存在符合条件的怪兽，将其回到持有者手卡。
		Duel.SendtoHand(g,nil,REASON_EFFECT)
	end
end
