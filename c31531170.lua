--共鳴する振動
-- 效果：
-- ①：对方的灵摆区域有2张卡存在的场合，以那2张卡为对象才能发动。那2张卡在对方的灵摆区域存在，这个回合自己灵摆召唤的场合，可以用对方一组灵摆刻度来灵摆召唤。那个场合，不是从额外卡组中不能把怪兽灵摆召唤。
function c31531170.initial_effect(c)
	-- ①：对方的灵摆区域有2张卡存在的场合，以那2张卡为对象才能发动。那2张卡在对方的灵摆区域存在，这个回合自己灵摆召唤的场合，可以用对方一组灵摆刻度来灵摆召唤。那个场合，不是从额外卡组中不能把怪兽灵摆召唤。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetTarget(c31531170.target)
	e1:SetOperation(c31531170.activate)
	c:RegisterEffect(e1)
end
-- ①效果的发动检查与取对象：确认本回合自己尚有灵摆召唤机会（或有额外灵摆召唤效果），且对方灵摆区存在2张可作为对象的卡，并将那2张卡设为连锁对象
function c31531170.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return false end
	-- 若全局灵摆召唤记录变量aux.PendulumChecklist尚未初始化则置为0
	if not aux.PendulumChecklist then aux.PendulumChecklist=0 end
	-- 发动合法性检查：自己本回合尚未进行过通常灵摆召唤或受额外灵摆召唤效果影响，且对方灵摆区存在2张可成为对象的卡
	if chk==0 then return (aux.PendulumChecklist&(0x1<<tp)==0 or Duel.IsPlayerAffectedByEffect(tp,EFFECT_EXTRA_PENDULUM_SUMMON)) and Duel.IsExistingTarget(nil,tp,0,LOCATION_PZONE,2,nil) end
	-- 获取对方灵摆区的所有卡（此时为2张）
	local g=Duel.GetFieldGroup(tp,0,LOCATION_PZONE)
	-- 将获取到的对方灵摆区2张卡设为当前连锁的对象
	Duel.SetTargetCard(g)
end
-- ①效果的处理函数：获取对方左右灵摆区当前的卡并校验仍与本效果联系，为左侧灵摆卡注册供双方可用的额外灵摆召唤规则效果，并在两张卡上分别记录对方的FieldID以绑定组合
function c31531170.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 取得对方灵摆区序号0（左刻度）的当前卡片
	local tc1=Duel.GetFieldCard(1-tp,LOCATION_PZONE,0)
	-- 取得对方灵摆区序号1（右刻度）的当前卡片
	local tc2=Duel.GetFieldCard(1-tp,LOCATION_PZONE,1)
	-- [真实脚本缺陷 / YGO330] 未对Duel.GetFieldCard返回的tc1与tc2判空即直接调用:IsRelateToEffect(e)。由于本卡为可被连锁的魔法卡，若对方在连锁中用旋风等效果将任一灵摆区的卡破坏或移走，对应的GetFieldCard将返回nil，此处会抛出attempt to index a nil value引发Lua运行时崩溃。正确写法应先判空：if not tc1 or not tc2 or not tc1:IsRelateToEffect(e) or not tc2:IsRelateToEffect(e) then return end。
	if not tc1:IsRelateToEffect(e) or not tc2:IsRelateToEffect(e) then return end
	-- 那2张卡在对方的灵摆区域存在，这个回合自己灵摆召唤的场合，可以用对方一组灵摆刻度来灵摆召唤。那个场合，不是从额外卡组中不能把怪兽灵摆召唤。
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetDescription(1163)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_SPSUMMON_PROC_G)
	e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE+EFFECT_FLAG_BOTH_SIDE)
	e1:SetRange(LOCATION_PZONE)
	e1:SetCondition(c31531170.pendcon)
	e1:SetOperation(c31531170.pendop)
	e1:SetValue(SUMMON_TYPE_PENDULUM)
	e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
	tc1:RegisterEffect(e1)
	tc1:RegisterFlagEffect(31531170,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,tc2:GetFieldID())
	tc2:RegisterFlagEffect(31531170,RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END,0,1,tc1:GetFieldID())
end
-- 赋予对方左灵摆卡的灵摆召唤手续判定条件：校验自己尚有灵摆召唤次数、对方右灵摆卡仍为发动时绑定的同一张卡、额外怪兽格有空位，且额外卡组存在满足刻度区间的怪兽
function c31531170.pendcon(e,c,og)
	if c==nil then return true end
	local tp=e:GetOwnerPlayer()
	-- 收集玩家tp当前受到的所有额外灵摆召唤(EFFECT_EXTRA_PENDULUM_SUMMON)效果
	local eset={Duel.IsPlayerAffectedByEffect(tp,EFFECT_EXTRA_PENDULUM_SUMMON)}
	-- 若tp本回合已使用过通常灵摆召唤且没有可用的额外灵摆召唤效果，则返回false
	if aux.PendulumChecklist&(0x1<<tp)~=0 and #eset==0 then return false end
	-- 获取对方灵摆区序号1（右刻度）的当前卡片
	local rpz=Duel.GetFieldCard(1-tp,LOCATION_PZONE,1)
	if rpz==nil or rpz:GetFieldID()~=c:GetFlagEffectLabel(31531170) then return false end
	local lscale=c:GetLeftScale()
	local rscale=rpz:GetRightScale()
	if lscale>rscale then lscale,rscale=rscale,lscale end
	-- 计算tp能从额外卡组特殊召唤怪兽的可用格子数
	local ft=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM)
	if ft<=0 then return false end
	if og then
		-- 若传入候选集合og，检查og中是否存在满足灵摆刻度及召唤条件的怪兽
		return og:IsExists(aux.PConditionFilter,1,nil,e,tp,lscale,rscale,eset)
	else
		-- 检查tp的额外卡组中是否存在至少1只满足灵摆刻度及召唤条件的怪兽
		return Duel.IsExistingMatchingCard(aux.PConditionFilter,tp,LOCATION_EXTRA,0,1,nil,e,tp,lscale,rscale,eset)
	end
end
-- 借用对方灵摆刻度进行灵摆召唤的具体处理：仅限从额外卡组筛选并让玩家选择怪兽，消耗通常或额外灵摆召唤次数后加入待召唤组sg并提示双方
function c31531170.pendop(e,tp,eg,ep,ev,re,r,rp,c,sg,og)
	local tp=e:GetOwnerPlayer()
	-- 收集玩家tp当前受到的所有额外灵摆召唤效果
	local eset={Duel.IsPlayerAffectedByEffect(tp,EFFECT_EXTRA_PENDULUM_SUMMON)}
	-- 获取对方灵摆区序号1（右刻度）的当前卡片
	local rpz=Duel.GetFieldCard(1-tp,LOCATION_PZONE,1)
	local lscale=c:GetLeftScale()
	local rscale=rpz:GetRightScale()
	if lscale>rscale then lscale,rscale=rscale,lscale end
	-- 计算tp能从额外卡组特殊召唤怪兽的可用格子数
	local ft=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM)
	-- 检测【青眼精灵龙】(59822133)的怪兽效果是否生效中。禁止双方同时特殊召唤2只以上怪兽
	if Duel.IsPlayerAffectedByEffect(tp,59822133) then ft=1 end
	-- 检测「召唤之门」(29724053)是否生效，若生效则读取本回合剩余的额外卡组特召上限
	local ect=c29724053 and Duel.IsPlayerAffectedByEffect(tp,29724053) and c29724053[tp]
	if ect~=nil then ft=math.min(ft,ect) end
	local tg=nil
	if og then
		-- 若传入候选集合og，仅筛选其中位于额外卡组(LOCATION_EXTRA)且符合灵摆召唤条件的怪兽
		tg=og:Filter(Card.IsLocation,nil,LOCATION_EXTRA):Filter(aux.PConditionFilter,nil,e,tp,lscale,rscale,eset)
	else
		-- 获取tp额外卡组中所有符合灵摆刻度及召唤条件的怪兽
		tg=Duel.GetMatchingGroup(aux.PConditionFilter,tp,LOCATION_EXTRA,0,nil,e,tp,lscale,rscale,eset)
	end
	local ce=nil
	-- 判定tp本回合是否仍保有常规的1次灵摆召唤机会
	local b1=aux.PendulumChecklist&(0x1<<tp)==0
	local b2=#eset>0
	if b1 and b2 then
		local options={1163}
		for _,te in ipairs(eset) do
			table.insert(options,te:GetDescription())
		end
		-- 当同时拥有常规灵摆召唤和额外灵摆召唤时，让玩家选择本次使用哪一种次数
		local op=Duel.SelectOption(tp,table.unpack(options))
		if op>0 then
			ce=eset[op]
		end
	elseif b2 and not b1 then
		local options={}
		for _,te in ipairs(eset) do
			table.insert(options,te:GetDescription())
		end
		-- 当常规灵摆召唤已用尽但存在多个额外灵摆召唤效果时，让玩家选择要使用哪一个效果
		local op=Duel.SelectOption(tp,table.unpack(options))
		ce=eset[op+1]
	end
	-- 提示玩家选择要特殊召唤（灵摆召唤）的卡
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
	-- 从额外卡组候选怪兽tg中选择0至ft只符合所选次数规则ce的怪兽
	local g=tg:FilterSelect(tp,aux.PConditionExtraFilterSpecific,0,ft,nil,e,tp,lscale,rscale,ce)
	if #g==0 then return end
	if ce then
		-- 若消耗了额外灵摆召唤效果ce，显示该效果来源卡的发动动画
		Duel.Hint(HINT_CARD,0,ce:GetOwner():GetOriginalCode())
		ce:UseCountLimit(tp)
	else
		-- 若消耗的是常规灵摆召唤次数，将tp对应的标志位置1
		aux.PendulumChecklist=aux.PendulumChecklist|(0x1<<tp)
	end
	-- 显示「共鸣的振动」(31531170)的卡片效果适用动画
	Duel.Hint(HINT_CARD,0,31531170)
	sg:Merge(g)
	-- 高亮提示作为本次灵摆召唤刻度使用的左灵摆卡c
	Duel.HintSelection(Group.FromCards(c))
	-- 高亮提示作为本次灵摆召唤刻度使用的右灵摆卡rpz
	Duel.HintSelection(Group.FromCards(rpz))
end
