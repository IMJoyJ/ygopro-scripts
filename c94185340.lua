--サクリファイス・ランクアップ
-- 效果：
-- 这个卡名的卡在1回合只能发动1张。
-- ①：以自己场上1只超量怪兽为对象才能发动。那只怪兽2个超量素材除外，比那只怪兽阶级高1阶的1只超量怪兽从额外卡组特殊召唤。这个效果特殊召唤的怪兽在这个回合不能攻击。
function c94185340.initial_effect(c)
	-- 这个卡名的卡在1回合只能发动1张。①：以自己场上1只超量怪兽为对象才能发动。那只怪兽2个超量素材除外，比那只怪兽阶级高1阶的1只超量怪兽从额外卡组特殊召唤。这个效果特殊召唤的怪兽在这个回合不能攻击。（注：e1 的 SetCategory 漏写 CATEGORY_REMOVE，详见第39行注释）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(94185340,0))
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetCountLimit(1,94185340+EFFECT_COUNT_CODE_OATH)
	e1:SetTarget(c94185340.target)
	e1:SetOperation(c94185340.activate)
	c:RegisterEffect(e1)
end
-- 定义对象超量怪兽的过滤函数：必须是表侧表示的超量怪兽、持有至少2个超量素材，且额外卡组存在高1阶的合法特殊召唤目标。
function c94185340.filter1(c,e,tp)
	local rk=c:GetRank()
	return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:GetOverlayCount()>=2
		-- 检查额外卡组是否存在阶级为对象阶级+1、且能正常特殊召唤的超量怪兽。
		and Duel.IsExistingMatchingCard(c94185340.filter2,tp,LOCATION_EXTRA,0,1,nil,e,tp,rk+1)
end
-- 定义额外卡组特召目标过滤函数：阶级必须等于指定值 rk、可被本效果特殊召唤且额外卡组出怪格子足够。
function c94185340.filter2(c,e,tp,rk)
	-- 检查该卡阶级是否为 rk、是否可被本效果特殊召唤，以及从额外卡组特殊召唤的可用空格数是否大于0。
	return c:IsRank(rk) and c:IsCanBeSpecialSummoned(e,0,tp,false,false) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0
end
-- ①效果的目标处理函数：校验玩家能否执行除外操作以及自己场上是否存在合法的超量怪兽对象。
function c94185340.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and c94185340.filter1(chkc,e,tp) end
	-- 发动条件检测：确认当前玩家未被禁止除外卡片。
	if chk==0 then return Duel.IsPlayerCanRemove(tp)
		-- 发动条件检测：确认自己怪兽区存在至少1只符合条件的超量怪兽可作为对象。
		and Duel.IsExistingTarget(c94185340.filter1,tp,LOCATION_MZONE,0,1,nil,e,tp) end
	-- 提示玩家选择作为效果对象的超量怪兽。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 从自己怪兽区选择1只符合条件的超量怪兽作为效果对象。
	Duel.SelectTarget(tp,c94185340.filter1,tp,LOCATION_MZONE,0,1,1,nil,e,tp)
	-- 设置连锁操作信息：登记从额外卡组特殊召唤1只怪兽的操作（此处未登记 CATEGORY_REMOVE 的操作信息，配合 e1 漏写 CATEGORY_REMOVE）。
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA)
end
-- ①效果的处理函数：从对象超量怪兽的素材中选2个表侧除外，再从额外卡组选高1阶的1只怪兽特殊召唤并赋予本回合不能攻击的限制。
function c94185340.activate(e,tp,eg,ep,ev,re,r,rp)
	-- 获取发动时指定的自己超量怪兽对象。
	local tc=Duel.GetFirstTarget()
	if not tc:IsRelateToEffect(e) then return end
	local g=tc:GetOverlayGroup()
	-- 提示玩家选择要除外的超量素材卡。
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)  --"请选择要除外的卡"
	local rg=g:FilterSelect(tp,Card.IsAbleToRemove,2,2,nil,POS_FACEUP)
	-- 【脚本缺陷 / YGO402】真实缺陷：本行调用 Duel.Remove 将对象超量怪兽的2个超量素材表侧除外（属卡文确定执行的处理），但 e1 第8行 SetCategory 仅写了 CATEGORY_SPECIAL_SUMMON，漏写了 CATEGORY_REMOVE（且 target 中也未设置 CATEGORY_REMOVE 的 SetOperationInfo）。影响：依赖 e:IsHasCategory(CATEGORY_REMOVE) 判定的效果无法识别本效果包含除外处理。正确写法应为 e1:SetCategory(CATEGORY_REMOVE+CATEGORY_SPECIAL_SUMMON) 并在 target 中补充相应信息。
	if #rg>0 and Duel.Remove(rg,POS_FACEUP,REASON_EFFECT)==2 and tc:IsFaceup() then
		-- 提示玩家选择要特殊召唤的怪兽。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 从额外卡组选择1只阶级比对象怪兽高1阶的怪兽。
		local sg=Duel.SelectMatchingCard(tp,c94185340.filter2,tp,LOCATION_EXTRA,0,1,1,nil,e,tp,tc:GetRank()+1)
		local sc=sg:GetFirst()
		-- 以分步特殊召唤方式（SpecialSummonStep）将选中的怪兽以表侧表示特殊召唤到自己场上。
		if sc and Duel.SpecialSummonStep(sc,0,tp,tp,false,false,POS_FACEUP) then
			-- 这个效果特殊召唤的怪兽在这个回合不能攻击（注册持续到回合结束阶段且无法被无效的不能攻击单卡效果）。
			local e1=Effect.CreateEffect(e:GetHandler())
			e1:SetDescription(aux.Stringid(94185340,1))  --"「牲祭升阶」的效果特殊召唤"
			e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_CANNOT_ATTACK)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
			sc:RegisterEffect(e1)
		end
		-- 结束分步特殊召唤流程，触发特殊召唤成功的相关时点与处理。
		Duel.SpecialSummonComplete()
	end
end
