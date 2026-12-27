--Imposter Shift
-- 效果：
-- 场上的卡为对象的对方场上发动的怪兽的效果处理时，作为对象的卡在那只对方怪兽不同纵列存在的场合，对方可以从自身墓地把1张卡除外。不除外的场合，那个效果无效。
-- 可以从自己墓地把1只怪兽除外；在自己场上把持有那只怪兽相同等级的1只「欺诈师衍生物」（念动力族·地·攻800/守800）特殊召唤。
-- 「欺诈转移」的这个效果1回合只能使用1次。
local s,id,o=GetID()
-- 初始化「欺诈转移」：注册永续陷阱的发动效果、拦截不同纵列对方怪兽取对象效果的不入连锁连续效果，以及除外己方墓地怪兽特殊召唤衍生物的起动效果
function s.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 对应效果原文：场上的卡为对象的对方场上发动的怪兽的效果处理时，作为对象的卡在那只对方怪兽不同纵列存在的场合，对方可以从自身墓地把1张卡除外。不除外的场合，那个效果无效。
	local e2=Effect.CreateEffect(c)
	-- 【非功能缺陷/Info 冗余提示】YGO402 诊断属实但不影响实际运行：e2 是不入连锁的 EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS 效果，无需调用 SetCategory(CATEGORY_DISABLE)（SetCategory 仅用于入连锁效果供连锁信息检测），可删去以符合脚本规范
	e2:SetCategory(CATEGORY_DISABLE)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVING)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCondition(s.discon)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
	-- 对应效果原文：可以从自己墓地把1只怪兽除外；在自己场上把持有那只怪兽相同等级的1只「欺诈师衍生物」（念动力族·地·攻800/守800）特殊召唤。「欺诈转移」的这个效果1回合只能使用1次。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e3:SetCategory(CATEGORY_TOKEN+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetCountLimit(1,id)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCost(s.tokencost)
	e3:SetTarget(s.tokentg)
	e3:SetOperation(s.tokenop)
	c:RegisterEffect(e3)
end
-- 过滤函数：判定目标卡仍在场上、与该连锁 ev 保持关联，且不在发动效果的怪兽 rc 所在纵列（含同纵列魔陷区及额外怪兽区）
function s.tfilter(c,rc,ev)
	return c:IsOnField() and c:IsRelateToChain(ev) and not rc:GetColumnGroup():IsContains(c)
end
-- e2 的发动条件：检查对方在怪兽区域发动的取对象怪兽效果、该效果可被无效、发动怪兽仍在场上且控制权仍在对方手中，且至少有1张与连锁关联的对象卡位于不同纵列
function s.discon(e,tp,eg,ep,ev,re,r,rp)
	-- 获取连锁 ev 的发动位置
	local loc=Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)
	if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
	-- 获取连锁 ev 的所有对象卡组成的卡片组
	local tg=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
	local rc=re:GetHandler()
	-- 检查连锁发动者为对方、该连锁效果可被无效、发动类型是怪兽效果且发动位置在主要/额外怪兽区
	return rp==1-tp and Duel.IsChainDisablable(ev) and re:IsActiveType(TYPE_MONSTER) and loc==LOCATION_MZONE
		and rc:IsRelateToChain(ev) and rc:IsControler(rp) and rc:IsType(TYPE_MONSTER)
		and tg and tg:IsExists(s.tfilter,1,rc,rc,ev)
end
-- e2 的效果处理：允许对方从自身墓地除外1张卡来避免效果被无效，否则提示本卡并无效该连锁效果（注意：函数内第47行提示玩家参数错误、第48行 IsAbleToRemove 额外玩家参数写错，详见对应行注释）
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local res=false
	-- 检查对方墓地是否存在可被对方除外的卡（受王家长眠之谷过滤），若存在则询问对方(1-tp)是否从墓地除外1张卡
	if Duel.IsExistingMatchingCard(aux.NecroValleyFilter(Card.IsAbleToRemove),tp,0,LOCATION_GRAVE,1,nil,1-tp) and Duel.SelectYesNo(1-tp,aux.Stringid(id,2)) then  --"是否把卡除外？（欺诈转移）"
		-- 【真实缺陷 / YGO126】提示对象玩家参数错误：Duel.Hint(HINT_SELECTMSG, tp, HINTMSG_REMOVE) 把选择提示发给了己方 tp，但紧随其后的 Duel.SelectMatchingCard 由对方 1-tp 操作，导致对方收不到“请选择要除外的卡”提示而己方误收提示；应改为 Duel.Hint(HINT_SELECTMSG, 1-tp, HINTMSG_REMOVE)
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
		-- 【真实缺陷】过滤额外玩家参数写错：让对方(1-tp)选择自身墓地1张卡时，传入 Card.IsAbleToRemove 的第2参数（操作玩家）误写为 tp，与第46行检查及第49行 Duel.Remove 使用的 1-tp 不一致；若双方除外权限不同（如仅对方可除外而己方不能），对方选是后将选不出卡并错误导致效果被无效，应将末尾参数 tp 改为 1-tp
		local g=Duel.SelectMatchingCard(1-tp,aux.NecroValleyFilter(Card.IsAbleToRemove),tp,0,LOCATION_GRAVE,1,1,nil,tp)
		-- 若成功选中卡并以对方(1-tp)为操作玩家将其表侧效果除外，则标记 res=true 以免效果被无效
		if g:GetCount()>0 and Duel.Remove(g,POS_FACEUP,REASON_EFFECT,1-tp)>0 then
			res=true
		end
	end
	if not res then
		-- 播放「欺诈转移」的效果适用动画提示
		Duel.Hint(HINT_CARD,0,id)
		-- 使对方该连锁 ev 的怪兽效果无效
		Duel.NegateEffect(ev)
	end
end
-- e3 代价过滤函数：筛选墓地中可作为代价除外、等级1以上的表侧/公开怪兽，且检查己方能否特殊召唤对应等级的「欺诈师衍生物」（念动力族·地·攻800/守800）
function s.cfilter(c,tp)
	return c:IsType(TYPE_MONSTER) and c:IsAbleToRemoveAsCost() and c:IsLevelAbove(1) and c:IsFaceupEx()
		-- 检查己方当前能否特殊召唤与被除外怪兽同等级、念动力族·地属性·攻800/守800 的「欺诈师衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,800,800,c:GetLevel(),RACE_PSYCHO,ATTRIBUTE_EARTH)
end
-- e3 的代价函数：检查并从己方墓地选择1只符合条件的怪兽，记录其等级至 Label 后以代价将其表侧除外（排除项 c 位于魔陷区，在墓地筛选中语义多余但无害）
function s.tokencost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	-- 代价发动前检查：确认己方墓地存在至少1只符合条件的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_GRAVE,0,1,c,tp) end
	-- 向己方发送“请选择要除外的卡”的选择提示
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	-- 让己方从己方墓地选择1只满足 s.cfilter 的怪兽
	local tc=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_GRAVE,0,1,1,c,tp):GetFirst()
	e:SetLabel(tc:GetLevel())
	-- 将选中的怪兽以表侧表示作为代价除外
	Duel.Remove(tc,POS_FACEUP,REASON_COST)
end
-- e3 的目标函数：要求已执行代价检查且怪兽区有空位，并设置包含衍生物与特殊召唤的操作信息
function s.tokentg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查代价是否已校验通过（与 tokencost 的 IsPlayerCanSpecialSummonMonster 配合）且己方主要怪兽区仍有空位
	if chk==0 then return e:IsCostChecked() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 end
	-- 登记预计执行产生衍生物的操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,1,0,0)
	-- 登记预计执行特殊召唤的操作信息（数量1）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,0,0)
end
-- e3 的效果处理：读取代价怪兽等级，在己方怪兽区有空位且允许特召时创建「欺诈师衍生物」并修改其等级后表侧特殊召唤到己方场上
function s.tokenop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local lv=e:GetLabel()
	-- 处理时重新检查己方怪兽区是否有空位
	if Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		-- 处理时重新检查己方能否特殊召唤该等级的「欺诈师衍生物」
		and Duel.IsPlayerCanSpecialSummonMonster(tp,id+o,0,TYPES_TOKEN_MONSTER,800,800,lv,RACE_PSYCHO,ATTRIBUTE_EARTH) then
		-- 为己方创建1只「欺诈师衍生物」卡片实例
		local tk=Duel.CreateToken(tp,id+o)
		-- 对应效果原文：在自己场上把持有那只怪兽相同等级的1只「欺诈师衍生物」（念动力族·地·攻800/守800）特殊召唤。
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_CHANGE_LEVEL)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TOFIELD)
		e1:SetValue(lv)
		tk:RegisterEffect(e1,true)
		-- 将已赋予等级的衍生物以表侧表示特殊召唤到己方场上
		Duel.SpecialSummon(tk,0,tp,tp,false,false,POS_FACEUP)
	end
end
