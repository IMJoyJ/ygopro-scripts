--閃刀機関－マルチロール
-- 效果：
-- ①：1回合1次，以这张卡以外的自己场上1张卡为对象才能发动。这个回合，对方不能对应自己的魔法卡的发动把魔法·陷阱·怪兽的效果发动。并且，再把作为对象的卡送去墓地。
-- ②：自己·对方的结束阶段才能发动。选最多有这个回合这张卡表侧表示存在期间自己发动的「闪刀」魔法卡数量的自己墓地的「闪刀」魔法卡在自己场上盖放（同名卡最多1张）。这个效果盖放的卡从场上离开的场合除外。
function c24010609.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- ①：1回合1次，以自己场上1张其他卡为对象才能发动。这个回合，对方不能对应自己的魔法卡的发动把魔法·陷阱·怪兽的效果发动。并且，再把作为对象的卡送去墓地。
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(24010609,0))
	e2:SetCategory(CATEGORY_TOGRAVE)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetTarget(c24010609.tgtg)
	e2:SetOperation(c24010609.tgop)
	c:RegisterEffect(e2)
	-- ②：自己·对方的结束阶段才能发动。把最多有这个回合这张卡表侧表示存在期间自己发动的「闪刀」魔法卡数量的「闪刀」魔法卡从自己墓地到自己场上盖放（同名卡最多1张）。这个效果盖放的卡从场上离开的场合除外。
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(24010609,1))
	e3:SetCategory(CATEGORY_LEAVE_GRAVE+CATEGORY_SSET)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_PHASE+PHASE_END)
	e3:SetRange(LOCATION_SZONE)
	e3:SetCountLimit(1)
	e3:SetTarget(c24010609.settg)
	e3:SetOperation(c24010609.setop)
	c:RegisterEffect(e3)
	-- 记录这个回合这张卡表侧表示存在期间自己发动的「闪刀」魔法卡数量（以自身 FlagEffect 标签累加，连锁被无效时由 e5 减1）
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e4:SetCode(EVENT_CHAINING)
	e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
	e4:SetRange(LOCATION_SZONE)
	e4:SetOperation(c24010609.regop)
	c:RegisterEffect(e4)
	local e5=e4:Clone()
	e5:SetCode(EVENT_CHAIN_NEGATED)
	e5:SetOperation(c24010609.regop2)
	c:RegisterEffect(e5)
end
-- ①效果的目标检查与取对象：确认本回合未适用过同效果且自己场上存在除这张卡以外的卡，选择1张作为对象并声明送去墓地的操作信息
function c24010609.tgtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local c=e:GetHandler()
	if chkc then return chkc:IsOnField() and chkc:IsControler(tp) and chkc~=c end
	-- 发动条件检查：确认自己本回合尚未注册标识 24010610（未适用过①效果），且自己场上存在除这张卡以外的卡
	if chk==0 then return Duel.GetFlagEffect(tp,24010610)==0 and Duel.IsExistingTarget(nil,tp,LOCATION_ONFIELD,0,1,c) end
	-- 向自己玩家发送提示：请选择要送去墓地的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)  --"请选择要送去墓地的卡"
	-- 让玩家从自己场上选择1张除这张卡以外的卡作为本次连锁的对象
	local g=Duel.SelectTarget(tp,nil,tp,LOCATION_ONFIELD,0,1,1,c)
	-- 声明本次效果将把目标卡 g 送去墓地（CATEGORY_TOGRAVE）
	Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,g,1,0,0)
end
-- ①效果的处理：注册持续到回合结束的对自己魔法卡发动的连锁限制效果及标识，若对象仍与效果有联系则在中断后将其送去墓地
function c24010609.tgop(e,tp,eg,ep,ev,re,r,rp)
	-- 这个回合，对方不能对应自己的魔法卡的发动把魔法·陷阱·怪兽的效果发动。并且，再把作为对象的卡送去墓地。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_CHAINING)
	e1:SetOperation(c24010609.actop)
	e1:SetReset(RESET_PHASE+PHASE_END)
	-- 将防止对方连锁自己魔法卡发动的持续效果 e1 注册给玩家 tp（持续至回合结束）
	Duel.RegisterEffect(e1,tp)
	-- 为玩家 tp 注册标识 24010610（持续至回合结束），用于标记本回合已适用过①效果
	Duel.RegisterFlagEffect(tp,24010610,RESET_PHASE+PHASE_END,0,1)
	-- 获取①效果发动时选取的当前连锁对象卡 tc
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	-- 中断当前效果处理（使之后送去墓地的处理视为与前述效果不同时发生）
	Duel.BreakEffect()
	-- 以效果原因（REASON_EFFECT）将目标卡 tc 送去墓地
	Duel.SendtoGrave(tc,REASON_EFFECT)
end
-- 连锁限制回调：当玩家 tp 发动魔法卡的卡片发动（EFFECT_TYPE_ACTIVATE）时，调用 SetChainLimit 限制连锁
function c24010609.actop(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) and re:IsActiveType(TYPE_SPELL) then
		-- 设定当前连锁的连锁限制条件为 chainlm，阻止对方对应连锁
		Duel.SetChainLimit(c24010609.chainlm)
	end
end
-- 连锁限制判断函数：仅当要连锁的玩家 tp 与发动玩家 rp 相同时返回 true（对方不能连锁）
function c24010609.chainlm(e,rp,tp)
	return tp==rp
end
-- 计数递增回调：当玩家 tp 在这张卡表侧表示存在时发动「闪刀」魔法卡时，将自身标识 24010609 的计数加1（首次则注册标识并设为1）
function c24010609.regop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if re:GetHandler():IsSetCard(0x115) and re:IsActiveType(TYPE_SPELL) and rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) then
		local flag=c:GetFlagEffectLabel(24010609)
		if flag then
			c:SetFlagEffectLabel(24010609,flag+1)
		else
			c:RegisterFlagEffect(24010609,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,1)
		end
	end
end
-- 计数递减回调：当玩家 tp 发动的「闪刀」魔法卡的发动被无效时，将自身标识 24010609 的计数减1
function c24010609.regop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if re:GetHandler():IsSetCard(0x115) and re:IsActiveType(TYPE_SPELL) and rp==tp and re:IsHasType(EFFECT_TYPE_ACTIVATE) then
		local flag=c:GetFlagEffectLabel(24010609)
		if flag and flag>0 then
			c:SetFlagEffectLabel(24010609,flag-1)
		end
	end
end
-- 过滤条件：筛选卡名含有「闪刀」（0x115）、类型为魔法卡且可以盖放的卡
function c24010609.setfilter(c)
	return c:IsSetCard(0x115) and c:IsType(TYPE_SPELL) and c:IsSSetable()
end
-- ②效果的目标检查：确认本回合已记录发动过至少1张「闪刀」魔法卡且自己墓地存在符合条件的卡，并声明涉及墓地的操作信息
function c24010609.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	local ct=e:GetHandler():GetFlagEffectLabel(24010609)
	-- 发动条件检查：确认标识计数 ct 大于0，且自己墓地存在至少1张可盖放的「闪刀」魔法卡
	if chk==0 then return ct and ct>0 and Duel.IsExistingMatchingCard(c24010609.setfilter,tp,LOCATION_GRAVE,0,1,nil) end
	-- [脚本缺陷/YGO384] Duel.SetOperationInfo 第6参数误写为 0 而非 LOCATION_GRAVE。王家长眠之谷（c47355498）的 discheck 严格校验 v==LOCATION_GRAVE，此写法属于死代码，导致王谷无法在连锁检测时识别并无效该效果（目前仅靠 setop 里的 aux.NecroValleyFilter 兜底）。应将第6参数改为 LOCATION_GRAVE。
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
end
-- 子组选择校验函数：确保选出的卡中场地魔法最多1张、所有卡卡名互不相同（aux.dncheck），且非场地魔法数量不超过魔陷区空位数 ft
function c24010609.gselect(g,ft)
	local fc=g:FilterCount(Card.IsType,nil,TYPE_FIELD)
	-- 校验场地魔法数量不超过1、卡名均不同且占用魔陷区的卡数不超过空位数 ft
	return fc<=1 and aux.dncheck(g) and #g-fc<=ft
end
-- ②效果的处理：受王谷过滤后从墓地选出1至 min(ct,ft+1) 张符合 gselect 的「闪刀」魔法卡盖放到自己场上，并为每张盖放的卡赋予离场时除外的效果
function c24010609.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 从自己墓地取得所有满足 setfilter 且不受王家长眠之谷影响的「闪刀」魔法卡组成卡片组 g
	local g=Duel.GetMatchingGroup(aux.NecroValleyFilter(c24010609.setfilter),tp,LOCATION_GRAVE,0,nil)
	local ct=e:GetHandler():GetFlagEffectLabel(24010609) or 0
	-- 获取自己魔法与陷阱区域的可用空位数 ft
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if #g==0 or ct==0 then return end
	-- 向自己玩家发送提示：请选择要盖放的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)  --"请选择要盖放的卡"
	local tg=g:SelectSubGroup(tp,c24010609.gselect,false,1,math.min(ct,ft+1),ft)
	-- 将选出的卡片组 tg 盖放到自己场上，若实际成功盖放0张则直接结束处理
	if Duel.SSet(tp,tg)==0 then return end
	local tc=tg:GetFirst()
	while tc do
		-- 这个效果盖放的卡从场上离开的场合除外。
		local e1=Effect.CreateEffect(c)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetValue(LOCATION_REMOVED)
		e1:SetReset(RESET_EVENT+RESETS_REDIRECT)
		tc:RegisterEffect(e1)
		tc=tg:GetNext()
	end
end
