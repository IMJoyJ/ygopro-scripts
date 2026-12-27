--ゴヨウ・エンペラー
-- 效果：
-- 战士族·地属性的同调怪兽×2
-- ①：这张卡或者原本持有者是对方的自己怪兽战斗破坏对方怪兽送去墓地时才能发动。破坏的那只怪兽在自己场上特殊召唤。
-- ②：对方把怪兽特殊召唤时，把自己场上1只战士族·地属性的同调怪兽解放才能发动。得到那些怪兽的控制权。
-- ③：表侧表示的这张卡从场上离开的场合发动。自己场上的全部怪兽的控制权回归原本持有者。
function c59255742.initial_effect(c)
	-- 启用全局标记 GLOBALFLAG_BRAINWASHING_CHECK，用于支持③效果通过 EFFECT_REMOVE_BRAINWASHING 将控制权归还原本持有者的检测机制
	Duel.EnableGlobalFlag(GLOBALFLAG_BRAINWASHING_CHECK)
	c:EnableReviveLimit()
	-- 注册融合召唤手续：需要 2 只满足 ffilter（战士族·地属性的同调怪兽）的怪兽作为融合素材，且允许使用替代融合素材（insf=true）
	aux.AddFusionProcFunRep(c,c59255742.ffilter,2,true)
	-- ①：这张卡或者原本持有者是对方的自己怪兽战斗破坏对方怪兽送去墓地时才能发动。破坏的那只怪兽在自己场上特殊召唤。（此为本卡自身战斗破坏场合的诱发选发效果）
	local e1=Effect.CreateEffect(c)
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetCode(EVENT_BATTLE_DESTROYING)
	e1:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
	e1:SetCondition(c59255742.spcon)
	e1:SetTarget(c59255742.sptg)
	e1:SetOperation(c59255742.spop)
	c:RegisterEffect(e1)
	-- ①：这张卡或者原本持有者是对方的自己怪兽战斗破坏对方怪兽送去墓地时才能发动。破坏的那只怪兽在自己场上特殊召唤。（此为原本持有者是对方的自己怪兽战斗破坏对方怪兽场合的诱发选发效果）
	local e2=Effect.CreateEffect(c)
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCode(EVENT_BATTLE_DESTROYED)
	e2:SetCondition(c59255742.spcon2)
	e2:SetTarget(c59255742.sptg2)
	e2:SetOperation(c59255742.spop)
	c:RegisterEffect(e2)
	-- ②：对方把怪兽特殊召唤时，把自己场上1只战士族·地属性的同调怪兽解放才能发动。得到那些怪兽的控制权。（注意 target 第97行与 operation 第103行漏传 LOCATION_REASON_CONTROL，属真实缺陷）
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_CONTROL)
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e3:SetCode(EVENT_SPSUMMON_SUCCESS)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCost(c59255742.cost)
	e3:SetTarget(c59255742.target)
	e3:SetOperation(c59255742.operation)
	c:RegisterEffect(e3)
	-- ③：表侧表示的这张卡从场上离开的场合发动。自己场上的全部怪兽的控制权回归原本持有者。
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
	e4:SetCode(EVENT_LEAVE_FIELD)
	e4:SetCondition(c59255742.ctcon)
	e4:SetTarget(c59255742.cttg)
	e4:SetOperation(c59255742.ctop)
	c:RegisterEffect(e4)
end
c59255742.material_type=TYPE_SYNCHRO
-- 融合素材与②效果解放代价共用的过滤函数：检查卡片是否为地属性、战士族、同调怪兽
function c59255742.ffilter(c)
	return c:IsFusionAttribute(ATTRIBUTE_EARTH) and c:IsRace(RACE_WARRIOR) and c:IsFusionType(TYPE_SYNCHRO)
end
-- 自身①效果的发动条件函数：确认本卡仍在战斗关系中且非里侧表示，并且战斗对象已在墓地且为怪兽卡
function c59255742.spcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local bc=c:GetBattleTarget()
	if not c:IsRelateToBattle() or c:IsFacedown() then return false end
	return bc:IsLocation(LOCATION_GRAVE) and bc:IsType(TYPE_MONSTER)
end
-- 他卡①效果的发动条件函数：仅当同时被战破的怪兽为 1 只、破坏者（ReasonCard）控制者为自己且原本持有者为对方，且被破坏怪兽为因战斗送去墓地的怪兽时成立
function c59255742.spcon2(e,tp,eg,ep,ev,re,r,rp)
	local tc=eg:GetFirst()
	local rc=tc:GetReasonCard()
	return eg:GetCount()==1 and rc:IsControler(tp) and rc:GetOwner()~=tp
		and tc:IsType(TYPE_MONSTER) and tc:IsReason(REASON_BATTLE) and tc:IsLocation(LOCATION_GRAVE)
end
-- 自身①效果的发动检查与目标设置：检查自己怪兽区有空位且战斗对象怪兽能正常特殊召唤，将其记录为连锁对象并设置特殊召唤操作信息
function c59255742.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local bc=e:GetHandler():GetBattleTarget()
	-- 在发动合法性检查时，确认自己主要怪兽区至少有 1 个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and bc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 将战斗对象怪兽设置为当前连锁的对象（广义对象，不取对象效果的记录方式）
	Duel.SetTargetCard(bc)
	-- 设置当前连锁的操作信息：将特殊召唤该战斗对象怪兽 1 只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,bc,1,0,0)
end
-- 他卡①效果的发动检查与目标设置：取得被战破怪兽及其破坏者并核对空位与可特殊召唤性，设置为连锁对象及操作信息
function c59255742.sptg2(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=eg:GetFirst()
	local rc=tc:GetReasonCard()
	local bc=rc:GetBattleTarget()
	-- 在发动合法性检查时，确认自己主要怪兽区至少有 1 个可用空位
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and bc:IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 将战斗对象怪兽设置为当前连锁的对象
	Duel.SetTargetCard(bc)
	-- 设置当前连锁的操作信息：将特殊召唤该战斗对象怪兽 1 只
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,bc,1,0,0)
end
-- ①效果处理函数（两段共用）：取得连锁对象怪兽，若其仍与本效果有联系则在自己场上表侧表示特殊召唤
function c59255742.spop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取当前连锁中记录的对象怪兽
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) then
		-- 将目标怪兽在自己场上表侧表示特殊召唤（不无视召唤条件与苏生限制）
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
-- ②效果的代价过滤函数：要求是地属性·战士族·同调怪兽，且该卡离场后自己至少有 1 个用于转移控制权的怪兽区空位（此处正确使用了 LOCATION_REASON_CONTROL），并确保待夺取集合中存在非该卡自身的怪兽
function c59255742.costfilter(c,tp,g)
	-- 综合判定候选解放怪兽是否满足②效果的素材条件、控制权转移空位条件（含 LOCATION_REASON_CONTROL）以及非自身的夺取对象存在性
	return c59255742.ffilter(c) and Duel.GetMZoneCount(tp,c,tp,LOCATION_REASON_CONTROL)>0 and g:IsExists(aux.TRUE,1,c)
end
-- ②效果的代价函数：筛选对方特殊召唤且可转移控制权的怪兽集合，检查并选择解放自己场上 1 只满足 costfilter 的怪兽作为发动代价
function c59255742.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(c59255742.filter,nil,tp)
	-- 发动前检查自己场上是否存在至少 1 只满足解放及空位条件的战士族·地属性同调怪兽
	if chk==0 then return Duel.CheckReleaseGroup(tp,c59255742.costfilter,1,nil,tp,g) end
	-- 让玩家从满足条件的怪兽中选择 1 只作为解放代价
	local g=Duel.SelectReleaseGroup(tp,c59255742.costfilter,1,1,nil,tp,g)
	-- 以代价原因（REASON_COST）解放所选怪兽
	Duel.Release(g,REASON_COST)
end
-- ②效果待夺取怪兽过滤函数：要求由对方特殊召唤，且忽略空位检查（参数 true）时控制权允许被变更
function c59255742.filter(c,tp)
	return c:IsSummonPlayer(1-tp) and c:IsControlerCanBeChanged(true)
end
-- ②效果的目标函数：检查至少存在 1 只待夺取怪兽且满足空位条件，记录连锁对象与控制权操作信息（注意第97行漏传 LOCATION_REASON_CONTROL，属真实缺陷）
function c59255742.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local g=eg:Filter(c59255742.filter,nil,tp)
	-- [真实缺陷/YGO117] 调用 Duel.GetLocationCount(tp,LOCATION_MZONE) 未传第 3 参 tp 与第 4 参 LOCATION_REASON_CONTROL；据 ocgcore libduel.cpp:1960 与 field.cpp:706-708/778，默认 reason=LOCATION_REASON_TOFIELD 会额外调用 filter_must_use_mzone 并以错误原因查询 EFFECT_MAX_MZONE，与同卡第84行 costfilter 使用 LOCATION_REASON_CONTROL 不一致，在存在格子限制效果时会导致发动可用空位误判。应改为 Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_CONTROL)>=g:GetCount()-1
	if chk==0 then return g:GetCount()>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>=g:GetCount()-1 end
	-- 将待夺取的对方特殊召唤怪兽群记录为当前连锁对象（不取对象）
	Duel.SetTargetCard(g)
	-- 设置当前连锁的操作信息：变更上述怪兽的控制权
	Duel.SetOperationInfo(0,CATEGORY_CONTROL,g,g:GetCount(),0,0)
end
-- ②效果处理函数：筛选仍与本效果有联系的连锁对象怪兽，检查空位后获得其控制权（注意第103行漏传 LOCATION_REASON_CONTROL，属真实缺陷）
function c59255742.operation(e,tp,eg,ep,ev,re,r,rp)
	-- 从当前连锁对象中过滤出仍与本效果有联系（未离场等）的怪兽
	local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS):Filter(Card.IsRelateToEffect,nil,e)
	-- [真实缺陷/YGO117] 调用 Duel.GetLocationCount(tp,LOCATION_MZONE) 缺少第 3 参 tp 与第 4 参 LOCATION_REASON_CONTROL；默认 LOCATION_REASON_TOFIELD 会按放置到场而非控制权转移计算空位（见 ocgcore field.cpp:706-708/778），在受 EFFECT_MUST_USE_MZONE 或特定 EFFECT_MAX_MZONE 限制时可能误判空位不足而错误提前 return。应改为 Duel.GetLocationCount(tp,LOCATION_MZONE,tp,LOCATION_REASON_CONTROL)<g:GetCount()
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<g:GetCount() then return end
	-- 让当前玩家获得过滤后怪兽组的控制权（永久转移）
	Duel.GetControl(g,tp)
end
-- ③效果的发动条件函数：仅当本卡离场前的表示形式为表侧表示时满足触发条件
function c59255742.ctcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousPosition(POS_FACEUP)
end
-- ③效果的过滤函数：判定怪兽当前控制者与原本持有者是否不同（用于确认存在需回归控制权的怪兽）
function c59255742.ctfilter(c)
	return c:GetControler()~=c:GetOwner()
end
-- ③效果的发动合法性检查：确认自己怪兽区存在至少 1 只控制者与原本持有者不同的怪兽（注：必发效果下若无则空发或依规则判定）
function c59255742.cttg(e,tp,eg,ep,ev,re,r,rp,chk)
	-- 检查自己怪兽区是否存在至少 1 只控制权已被夺取的怪兽
	if chk==0 then return Duel.IsExistingMatchingCard(c59255742.ctfilter,tp,LOCATION_MZONE,0,1,nil) end
end
-- ③效果的处理函数：遍历自己怪兽区所有不受免疫影响且未挂标记的怪兽打上临时标记并存入 tg，注册场地 EFFECT_REMOVE_BRAINWASHING 效果令其控制权回归原本持有者，并注册在当前连锁结算完毕后清理标记与临时效果的 reset 监听器（注：代码第118、120行存在重复声明 local tc，且 e2 无 Operation 仅作 LabelObject 传递载体，属冗余遗留写法）
function c59255742.ctop(e,tp,eg,ep,ev,re,r,rp)
	-- 获取自己怪兽区内的全部怪兽
	local g=Duel.GetFieldGroup(tp,LOCATION_MZONE,0)
	local tc=g:GetFirst()
	local tg=Group.CreateGroup()
	local tc=g:GetFirst()
	while tc do
		if not tc:IsImmuneToEffect(e) and tc:GetFlagEffect(59255742)==0 then
			tc:RegisterFlagEffect(59255742,RESET_EVENT+RESETS_STANDARD,0,1)
			tg:AddCard(tc)
		end
		tc=g:GetNext()
	end
	tg:KeepAlive()
	-- ③：自己场上的全部怪兽的控制权回归原本持有者。（创建一个场地范围的洗脑解除效果，使带 59255742 标记且在怪兽区的怪兽包括里侧表示控制权回归原本持有者）
	local e1=Effect.CreateEffect(e:GetHandler())
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_REMOVE_BRAINWASHING)
	e1:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
	e1:SetTargetRange(LOCATION_MZONE,LOCATION_MZONE)
	-- 限定该洗脑解除效果仅作用于带有 1 个 59255742 标识效果的怪兽
	e1:SetTarget(aux.TargetEqualFunction(Card.GetFlagEffect,1,59255742))
	e1:SetLabelObject(tg)
	-- 将 wash/洗脑解除效果 e1 注册到当前玩家场上
	Duel.RegisterEffect(e1,tp)
	-- ③效果的辅助清理链对象：创建一个监听 EVENT_CHAIN_SOLVED 的空操作连续效果 e2，仅用于通过 LabelObject 持有 e1（历史遗留写法）
	local e2=Effect.CreateEffect(e:GetHandler())
	e2:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EVENT_CHAIN_SOLVED)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetLabelObject(e1)
	-- 将辅助连续效果 e2 注册到当前玩家场上
	Duel.RegisterEffect(e2,tp)
	-- ③效果处理结束后的清理机制：注册监听当前连锁 ID 的 EVENT_CHAIN_SOLVED 连续效果 e3，在本次连锁处理完毕时调用 reset 移除全部怪兽上的临时标记、销毁 tg 组并重置 e1/e2/e3
	local e3=Effect.CreateEffect(e:GetHandler())
	e3:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_CONTINUOUS)
	e3:SetCode(EVENT_CHAIN_SOLVED)
	e3:SetLabelObject(e2)
	-- 记录当前正在处理的连锁 ID，供 reset 回调精确匹配本次连锁结算完成事件
	e3:SetLabel(Duel.GetChainInfo(0,CHAININFO_CHAIN_ID))
	e3:SetOperation(c59255742.reset)
	-- 将清理监听效果 e3 注册到当前玩家场上
	Duel.RegisterEffect(e3,tp)
end
-- 清理回调函数：当本次连锁处理完毕（CHAIN_ID 匹配）时，移除 tg 中全部怪兽的 59255742 标记、删除群组并重置 e1、e2、e3
function c59255742.reset(e,tp,eg,ep,ev,re,r,rp)
	-- 判定刚刚结算完成的连锁 ID 是否等于创建时记录的本次连锁 ID
	if Duel.GetChainInfo(ev,CHAININFO_CHAIN_ID)==e:GetLabel() then
		local e2=e:GetLabelObject()
		local e1=e2:GetLabelObject()
		local tg=e1:GetLabelObject()
		-- 遍历此前记录的全部已标记怪兽以逐一清除临时标识效果
		for tc in aux.Next(tg) do
			tc:ResetFlagEffect(59255742)
		end
		tg:DeleteGroup()
		e1:Reset()
		e2:Reset()
		e:Reset()
	end
end
