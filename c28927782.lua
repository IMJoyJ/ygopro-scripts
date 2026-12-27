--ドラグニティ・ドライブ
-- 效果：
-- 这个卡名的①的效果1回合只能使用1次。
-- ①：可以从以下效果选择1个发动。这个回合，自己不是「龙骑兵团」怪兽不能特殊召唤。
-- ●以自己的魔法与陷阱区域1张「龙骑兵团」怪兽卡为对象才能发动。那张卡守备表示特殊召唤。
-- ●以自己场上1只「龙骑兵团」怪兽为对象才能发动。从自己墓地选1只「龙骑兵团」怪兽当作装备卡使用给作为对象的自己怪兽装备。
function c28927782.initial_effect(c)
	-- 永续魔陷/场地卡通用的“允许发动”空效果，无此效果则无法发动
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e1)
	-- 这个卡名的①的效果1回合只能使用1次。①：可以从以下效果选择1个发动。这个回合，自己不是「龙骑兵团」怪兽不能特殊召唤。●以自己的魔法与陷阱区域1张「龙骑兵团」怪兽卡为对象才能发动。那张卡守备表示特殊召唤。●以自己场上1只「龙骑兵团」怪兽为对象才能发动。从自己墓地选1只「龙骑兵团」怪兽当作装备卡使用给作为对象的自己怪兽装备。
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCode(EVENT_FREE_CHAIN)
	e2:SetHintTiming(0,TIMING_END_PHASE)
	e2:SetCountLimit(1,28927782)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetTarget(c28927782.eftg)
	e2:SetOperation(c28927782.efop)
	c:RegisterEffect(e2)
end
-- 定义选项1的过滤条件：检查魔陷区的卡是否为表侧表示、「龙骑兵团」（0x29）且可被本效果特殊召唤。
function c28927782.spfilter(c,e,tp)
	-- 【真实脚本缺陷 / YGO311】关联效果 efop 第 65 行仅以守备表示特殊召唤（POS_FACEUP_DEFENSE），但此处 IsCanBeSpecialSummoned(e,0,tp,false,false) 省略了第 6 参数 sumpos，默认为 POS_FACEUP（包含攻击表示）。若魔陷区存在无法守备表示特召的「龙骑兵团」连接怪兽或场上存在表示形式封锁时，会误判为可特召并允许非法发动/取对象。正确写法应补上第 6 参数 POS_FACEUP_DEFENSE：c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP_DEFENSE)。
	return c:IsFaceup() and c:IsSetCard(0x29) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
-- 定义选项2的目标怪兽过滤条件：自己怪兽区表侧表示的「龙骑兵团」怪兽，且墓地存在满足 eqfilter2 的可装备「龙骑兵团」怪兽。
function c28927782.eqfilter1(c,tp)
	-- 检查 c 是否表侧表示、「龙骑兵团」字段，且自己墓地至少有1只可作为装备卡使用的「龙骑兵团」怪兽。
	return c:IsFaceup() and c:IsSetCard(0x29) and Duel.IsExistingMatchingCard(c28927782.eqfilter2,tp,LOCATION_GRAVE,0,1,nil,c,tp)
end
-- 定义选项2的墓地装备过滤条件：属于「龙骑兵团」字段、是怪兽卡，且未被禁止作为卡效果对象/操作（not IsForbidden）。
function c28927782.eqfilter2(c,tc,tp)
	return c:IsSetCard(0x29) and c:IsType(TYPE_MONSTER) and not c:IsForbidden()
end
-- ①效果的目标函数：在 chkc 分支根据之前记录的选项 e:GetLabel() 分别校验选项1（魔陷区）或选项2（怪兽区）的对象合法性。
function c28927782.eftg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then
		if e:GetLabel()==0 then return chkc:IsLocation(LOCATION_SZONE) and chkc:IsControler(tp) and c28927782.spfilter(chkc,e,tp)
		else return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(tp) and c28927782.eqfilter1(chkc,tp) end
	end
	-- 检查选项1是否可发动：自己怪兽区至少有1个空格，且自己魔陷区存在满足 spfilter 的表侧表示「龙骑兵团」怪兽卡。
	local b1=Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(c28927782.spfilter,tp,LOCATION_SZONE,0,1,nil,e,tp)
	-- 检查选项2是否可发动：自己魔陷区至少有1个空格，且自己怪兽区存在满足 eqfilter1 的表侧表示「龙骑兵团」怪兽。
	local b2=Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(c28927782.eqfilter1,tp,LOCATION_MZONE,0,1,nil,tp)
	if chk==0 then return b1 or b2 end
	local op=0
	if b1 and b2 then
		-- 若两个选项均可发动，让玩家选择选项1（特殊召唤）或选项2（装备），返回 0 或 1。
		op=Duel.SelectOption(tp,aux.Stringid(28927782,1),aux.Stringid(28927782,2))  --"特殊召唤/装备"
	elseif b1 then
		-- 若仅选项1可发动，强制选择选项1（「特殊召唤」，op=0）。
		op=Duel.SelectOption(tp,aux.Stringid(28927782,1))  --"特殊召唤"
	-- 若仅选项2可发动，强制选择选项2（「装备」，op=1）。
	else op=Duel.SelectOption(tp,aux.Stringid(28927782,2))+1 end  --"装备"
	e:SetLabel(op)
	if op==0 then
		e:SetCategory(CATEGORY_SPECIAL_SUMMON)
		-- 向发动玩家发送提示信息：提示「请选择要特殊召唤的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)  --"请选择要特殊召唤的卡"
		-- 让玩家从自己魔陷区选择1张满足 spfilter 的「龙骑兵团」怪兽卡作为对象。
		local g=Duel.SelectTarget(tp,c28927782.spfilter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
		-- 设置操作信息：宣告本效果将特殊召唤已选中的卡片 g。
		Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,0,0)
	else
		e:SetCategory(0)
		-- 向发动玩家发送提示信息：提示「请选择表侧表示的卡」。
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)  --"请选择表侧表示的卡"
		-- 让玩家从自己怪兽区选择1只满足 eqfilter1 的「龙骑兵团」怪兽作为对象。
		Duel.SelectTarget(tp,c28927782.eqfilter1,tp,LOCATION_MZONE,0,1,1,nil,tp)
		-- 【真实脚本缺陷 / YGO384】此处 Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0) 第 6 参数 target_param 误写为 0 而非 LOCATION_GRAVE。全库仅【王家长眠之谷】(c47355498) 读取 CATEGORY_LEAVE_GRAVE，且严格校验第 6 参数是否等于 LOCATION_GRAVE，因此这里的 0 写法属于死代码、无法正确触发相关检测。应将第 6 参数改为 LOCATION_GRAVE。
		Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,nil,1,tp,0)
	end
end
-- ①效果的处理函数：按 e:GetLabel() 执行对应分支（从魔陷区守备表示特召，或从墓地选1只「龙骑兵团」怪兽当作装备卡装备给对象怪兽），并在效果处理后施加「直到回合结束时不是『龙骑兵团』怪兽不能特殊召唤」的自肃。
function c28927782.efop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if e:GetLabel()==0 then
		-- 获取选项1中选择的魔陷区对象卡 tc。
		local tc=Duel.GetFirstTarget()
		if tc and tc:IsRelateToEffect(e) then
			-- 将对象卡 tc 以表侧守备表示特殊召唤到自己场上。
			Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP_DEFENSE)
		end
	else
		-- 选项2处理前检查自己魔陷区是否仍有可用空格，无空格则直接结束装备分支。
		if Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
		-- 获取选项2中选择的自己场上对象怪兽 ec。
		local ec=Duel.GetFirstTarget()
		if ec:IsRelateToEffect(e) and ec:IsFaceup() then
			-- 向发动玩家发送提示信息：提示「请选择要装备的卡」。
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)  --"请选择要装备的卡"
			-- 让玩家从自己墓地选择1只满足 eqfilter2 且不受【王家长眠之谷】影响的「龙骑兵团」怪兽。
			local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(c28927782.eqfilter2),tp,LOCATION_GRAVE,0,1,1,nil,ec,tp)
			local tc=g:GetFirst()
			-- 执行装备操作：将选中的墓地怪兽 tc 作为发动玩家 tp 的装备卡装备给 ec；若失败则返回。
			if not tc or not Duel.Equip(tp,tc,ec) then return end
			-- 为当作装备卡使用的怪兽注册装备对象限制（EFFECT_EQUIP_LIMIT），使其仅能装备给本次的对象怪兽 ec，并在常规离场/里侧事件后重置。
			local e1=Effect.CreateEffect(c)
			e1:SetType(EFFECT_TYPE_SINGLE)
			e1:SetCode(EFFECT_EQUIP_LIMIT)
			e1:SetReset(RESET_EVENT+RESETS_STANDARD)
			e1:SetValue(c28927782.eqlimit2)
			e1:SetLabelObject(ec)
			tc:RegisterEffect(e1)
		end
	end
	-- 这个回合，自己不是「龙骑兵团」怪兽不能特殊召唤。注册直到回合结束时的玩家特召自肃效果（EFFECT_CANNOT_SPECIAL_SUMMON），通过 splimit 限制只能特召「龙骑兵团」怪兽。
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_OATH)
	e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
	e1:SetReset(RESET_PHASE+PHASE_END)
	e1:SetTargetRange(1,0)
	e1:SetLabelObject(e)
	e1:SetTarget(c28927782.splimit)
	-- 将特召自肃效果注册到发动玩家 tp 身上。
	Duel.RegisterEffect(e1,tp)
end
-- 特召自肃过滤函数 splimit：当要特殊召唤的怪兽 c 不属于「龙骑兵团」（0x29）字段时返回 true，禁止其特殊召唤。
function c28927782.splimit(e,c,sump,sumtype,sumpos,targetp,se)
	return not c:IsSetCard(0x29)
end
-- 装备限制值函数 eqlimit2：仅当被装备的目标怪兽 c 等于登记在 LabelObject 中的 ec 时返回 true。
function c28927782.eqlimit2(e,c)
	return c==e:GetLabelObject()
end
