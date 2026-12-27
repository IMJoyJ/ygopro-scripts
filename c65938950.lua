--綱引犬会
--not fully implemented
-- 效果：
-- ①：双方玩家在自身的抽卡阶段通常抽卡时，那是调整的场合，把那张卡给对方观看才能发动。把这个效果发动的玩家从卡组抽2张。
-- ②：这张卡的①的效果让对方抽卡的场合发动。自己失去2000基本分，这张卡送去墓地。
function c65938950.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：双方玩家在自身的抽卡阶段通常抽卡时，那是调整的场合，把那张卡给对方观看才能发动。把这个效果发动的玩家从卡组抽2张。
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_DRAW)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_BOTH_SIDE)
	e2:SetCode(EVENT_DRAW)
	e2:SetRange(LOCATION_FZONE)
	e2:SetCountLimit(1)
	e2:SetCondition(c65938950.drcon)
	e2:SetCost(c65938950.drcost)
	e2:SetTarget(c65938950.drtg)
	e2:SetOperation(c65938950.drop)
	c:RegisterEffect(e2)
	-- ②：这张卡的①的效果让对方抽卡的场合发动。自己失去2000基本分，这张卡送去墓地。
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOGRAVE)
	e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e3:SetCode(EVENT_CUSTOM+65938950)
	e3:SetRange(LOCATION_FZONE)
	e3:SetTarget(c65938950.lptg)
	e3:SetOperation(c65938950.lpop)
	c:RegisterEffect(e3)
end
-- 效果①的发动条件函数：检查是否为规则原因抽卡且触发玩家为当前回合玩家（隐患：脚本头部标注 not fully implemented，此处未检查 Duel.GetCurrentPhase()==PHASE_DRAW 限定抽卡阶段）
function c65938950.drcon(e,tp,eg,ep,ev,re,r,rp)
	-- 检查抽卡原因为规则原因且当前发动效果的玩家等于回合玩家（缺陷：未检查是否处于抽卡阶段 PHASE_DRAW，非抽卡阶段的规则抽卡可能误判）
	return r==REASON_RULE and tp==Duel.GetTurnPlayer()
end
-- 过滤函数：筛选未公开且属于调整的怪兽卡
function c65938950.tdfilter(c)
	return not c:IsPublic() and c:IsType(TYPE_TUNER)
end
-- 效果①的代价函数：从本次抽到的卡组中筛选未公开调整，存在则展示其中1张给对方并洗切手卡
function c65938950.drcost(e,tp,eg,ep,ev,re,r,rp,chk)
	-- [LUA106 核查：低风险代码瑕疵] 经查 ocgcore/libgroup.cpp:147-154，Group.Filter 对应的第2个 Lua 参数（C++ 参数索引3）仅识别 Card 或 Group 作为排除对象，传入数值 1 会被引擎直接忽略，且 tdfilter 仅接收1个参数故末尾 nil 亦无作用；不影响运行结果但属多余写法，建议清理为 eg:Filter(c65938950.tdfilter,nil)。
	local tg=eg:Filter(c65938950.tdfilter,1,nil)
	if chk==0 then return #tg>0 end
	-- 获取当前回合玩家
	local tunp=Duel.GetTurnPlayer()
	local tc=tg:GetFirst()
	if #tg>1 then
		-- 向当前回合玩家发送提示：请选择给对方确认的卡
		Duel.Hint(HINT_SELECTMSG,tunp,HINTMSG_CONFIRM)  --"请选择给对方确认的卡"
		tc=tg:Select(tunp,1,1,nil):GetFirst()
	end
	-- 将选中的调整卡展示给对方玩家观看
	Duel.ConfirmCards(1-tunp,tc)
	-- 洗切当前回合玩家的手卡以隐藏展示过的卡片位置
	Duel.ShuffleHand(tunp)
end
-- 效果①的发动检查与操作信息设置：确认回合玩家可以抽2张卡并登记抽卡操作信息
function c65938950.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 获取当前回合玩家
	local tunp=Duel.GetTurnPlayer()
	-- 检查当前回合玩家是否能因效果抽2张卡
	if chk==0 then return Duel.IsPlayerCanDraw(tunp,2) end
	-- 登记当前连锁将要让回合玩家抽2张卡的操作信息
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tunp,2)
end
-- 效果①的处理函数：让回合玩家抽2张卡；若成功且抽卡者不是本卡控制者，则触发自定义单体事件以连锁发动效果②
function c65938950.drop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取当前回合玩家
	local tunp=Duel.GetTurnPlayer()
	local cp=e:GetHandlerPlayer()
	-- 若回合玩家成功通过效果抽到卡且该玩家不是这张场地的控制者，则继续执行
	if Duel.Draw(tunp,2,REASON_EFFECT)>0 and tunp~=cp then
		-- 在本卡上触发自定义单体事件 EVENT_CUSTOM+65938950 以发动效果②
		Duel.RaiseSingleEvent(c,EVENT_CUSTOM+65938950,e,0,cp,0,0)
	end
end
-- 效果②的发动检查与操作信息设置：必发效果并登记将自身送去墓地的操作信息
function c65938950.lptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return true end
	-- 登记当前连锁将要把这张卡送去墓地的操作信息
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,c,1,0,0)
end
-- 效果②的处理函数：控制者失去2000基本分，若基本分确实减少且本卡仍与效果相关联则将自身送去墓地
function c65938950.lpop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 记录效果处理前本卡控制者的当前基本分
	local lp=Duel.GetLP(tp)
	-- 将本卡控制者的基本分设为原数值减2000（模拟失去2000基本分）
	Duel.SetLP(tp,lp-2000)
	-- 确认基本分实际下降（lp 减少）且这张卡仍在场并与本效果相关联
	if Duel.GetLP(tp)<lp and c:IsRelateToEffect(e) then
		-- 将这张卡作为效果处理送去墓地
		Duel.SendtoGrave(c,REASON_EFFECT)
	end
end
