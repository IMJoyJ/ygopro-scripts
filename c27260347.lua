--蛇眼の大炎魔
-- 效果：
-- 这个卡名的①②的效果1回合各能使用1次。
-- ①：这张卡和对方怪兽进行战斗的攻击宣言时才能发动。那只对方怪兽和这张卡各当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。
-- ②：这张卡是当作永续魔法卡使用的场合，以「蛇眼大炎魔」以外的自己墓地1只炎属性怪兽为对象才能发动。那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置，这张卡特殊召唤。
local s,id,o=GetID()
-- 初始化卡片效果：注册①与对方怪兽战斗的攻击宣言时将双方当作永续魔法卡置入原本持有者魔陷区的诱发效果（1回合1次），以及②当作永续魔法卡使用时将墓地炎属性怪兽置入魔陷区并特殊召唤自身的起动效果（1回合1次）
function s.initial_effect(c)
	-- ①：这张卡和对方怪兽进行战斗的攻击宣言时才能发动。那只对方怪兽和这张卡各当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置。（注：本卡名①②1回合各能使用1次）
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0))  --"放置到魔法与陷阱区域"
	e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.mvcon)
	e1:SetTarget(s.mvtg)
	e1:SetOperation(s.mvop)
	c:RegisterEffect(e1)
	-- ②：这张卡是当作永续魔法卡使用的场合，以「蛇眼大炎魔」以外的自己墓地1只炎属性怪兽为对象才能发动。那只怪兽当作永续魔法卡使用在原本持有者的魔法与陷阱区域表侧表示放置，这张卡特殊召唤。（注：本卡名①②1回合各能使用1次；且s.mvtg2与s.mvop2分别存在YGO304与YGO382诊断问题）
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1))  --"特殊召唤"
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1,id+o)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetCondition(s.mvcon2)
	e2:SetTarget(s.mvtg2)
	e2:SetOperation(s.mvop2)
	c:RegisterEffect(e2)
end
-- 效果①的发动条件函数mvcon：获取与本卡战斗的对方怪兽，按两张卡的原本持有者分别统计需要占用的魔陷区格数ft1/ft2，并确认对方控制战斗怪兽且双方魔陷区各有足够空位
function s.mvcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local ac=c:GetBattleTarget()
	local ft1=0
	local ft2=0
	if c:GetOwner()==tp then
		ft1=ft1+1
	else
		ft2=ft2+1
	end
	if ac and ac:GetOwner()==tp then
		ft1=ft1+1
	else
		ft2=ft2+1
	end
	-- 校验战斗怪兽ac存在、由对方控制且自己魔法与陷阱区域的可用空格数至少为ft1
	return ac and ac:IsControler(1-tp) and Duel.GetLocationCount(tp,LOCATION_SZONE)>=ft1
		-- 同时校验对方魔法与陷阱区域的可用空格数至少为ft2
		and Duel.GetLocationCount(1-tp,LOCATION_SZONE)>=ft2
end
-- 效果①的target回调：获取战斗怪兽ac，确认其非nil后将其设为广义对象（不取对象效果的关联追踪）
function s.mvtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local ac=c:GetBattleTarget()
	if chk==0 then return ac~=nil end
	-- 将战斗怪兽ac与当前连锁建立联系（不取对象）
	Duel.SetTargetCard(ac)
end
-- 效果①的operation回调前半：检查本卡与战斗怪兽均仍与效果关联、未被战破且对方仍控制ac，再按原本持有者重新计算并确认双方魔陷区空位足够
function s.mvop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时关联的战斗怪兽ac
	local ac=Duel.GetFirstTarget()
	if not ac:IsRelateToEffect(e) or not c:IsRelateToEffect(e) or ac:IsStatus(STATUS_BATTLE_DESTROYED) or c:IsStatus(STATUS_BATTLE_DESTROYED) or not ac:IsControler(1-tp) then return false end
	local ft1=0
	local ft2=0
	if c:GetOwner()==tp then
		ft1=ft1+1
	else
		ft2=ft2+1
	end
	if ac and ac:GetOwner()==tp then
		ft1=ft1+1
	else
		ft2=ft2+1
	end
	-- 处理时检查自己魔法与陷阱区域的可用空格数是否仍满足ft1
	if not (Duel.GetLocationCount(tp,LOCATION_SZONE)>=ft1)
		-- 同时检查对方魔法与陷阱区域的可用空格数是否仍满足ft2，任一不足则中止处理
		or not (Duel.GetLocationCount(1-tp,LOCATION_SZONE)>=ft2) then return false end
	if not ac:IsControler(1-tp) then return false end
	if ac:IsType(TYPE_MONSTER) and not ac:IsImmuneToEffect(e)
		-- 若对方战斗怪兽ac仍为怪兽且不受本效果免疫，则将其表侧表示移动到原本持有者的魔法与陷阱区域并启用其效果
		and Duel.MoveToField(ac,tp,ac:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 那只对方怪兽当作永续魔法卡使用（通过不可无效的单体EFFECT_CHANGE_TYPE将其种类改为永续魔法，离场或里侧表示时重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		ac:RegisterEffect(e1)
	end
	if not c:IsImmuneToEffect(e)
		-- 若这张卡自身不受本效果免疫，则将其表侧表示移动到原本持有者的魔法与陷阱区域并启用其效果
		and Duel.MoveToField(c,tp,c:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 那张卡（这张卡）当作永续魔法卡使用（通过不可无效的单体EFFECT_CHANGE_TYPE将其种类改为永续魔法，离场或里侧表示时重置）
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		c:RegisterEffect(e1)
	end
end
-- 效果②的发动条件函数mvcon2：确认这张卡当前正当作永续魔法卡使用（同时具有TYPE_SPELL与TYPE_CONTINUOUS）
function s.mvcon2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsType(TYPE_SPELL) and c:IsType(TYPE_CONTINUOUS)
end
-- 定义过滤函数filter2：筛选自己墓地中非「蛇眼大炎魔」、炎属性且在自己魔法与陷阱区域有空位时可选的卡（注：缺少not c:IsForbidden()校验，引发YGO382缺陷）
function s.filter2(c,tp)
	return not c:IsCode(id) and c:IsAttribute(ATTRIBUTE_FIRE)
		-- 校验自己魔法与陷阱区域当前有至少1个可用空格
		and Duel.GetLocationCount(tp,LOCATION_SZONE)>0
end
-- 效果②的target回调：校验对象转移、墓地目标、自己怪兽区空位以及本卡自身能否特殊召唤，并选取对象与声明操作信息（注：if chkc缺少控制者限定，存在YGO304提示）
function s.mvtg2(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	-- 【防御性缺陷/YGO304】对象转移校验if chkc仅检查了chkc:IsLocation(LOCATION_GRAVE) and s.filter2(chkc,tp)，缺少单侧控制者限定chkc:IsControler(tp)，与下方Duel.IsExistingTarget/SelectTarget仅限自己墓地（LOCATION_GRAVE,0）及卡文「自己墓地1只」不一致；虽然当前OCG暂无非场上转对象卡，但严谨写法应补充and chkc:IsControler(tp)
	if chkc then return chkc:IsLocation(LOCATION_GRAVE) and s.filter2(chkc,tp) end
	-- 发动前校验自己墓地是否存在至少1只满足filter2的炎属性怪兽可作为对象
	if chk==0 then return Duel.IsExistingTarget(s.filter2,tp,LOCATION_GRAVE,0,1,nil,tp)
		-- 同时校验自己怪兽区域是否有至少1个可用空格（用于特殊召唤这张卡自身）
		and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
	-- 向自己发送选择提示信息「请选择效果的对象」
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)  --"请选择效果的对象"
	-- 让玩家从自己墓地选择1只满足filter2的炎属性怪兽作为本效果的对象
	local g=Duel.SelectTarget(tp,s.filter2,tp,LOCATION_GRAVE,0,1,1,nil,tp)
	-- 声明当前连锁将使对象卡g离开墓地（1张，供王家长眠之谷等效果检测）
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,g,1,0,0)
	-- 声明当前连锁将特殊召唤这张卡自身（1张）
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
-- 效果②的operation回调：获取墓地对象卡，若关联且不受免疫则将其表侧表示置入原本持有者的魔陷区并改为永续魔法卡使用，随后特殊召唤本卡自身（注：缺少not tc:IsForbidden()校验，存在YGO382缺陷）
function s.mvop2(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	-- 获取发动时指定的墓地对象卡tc
	local tc=Duel.GetFirstTarget()
	if tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e)
		-- 【脚本缺陷/YGO382】此处将墓地卡tc经Duel.MoveToField置入魔陷区，但s.filter2与s.mvop2均未校验not tc:IsForbidden() / IsCanBePlacedOnField()；经核实ocgcore的duel_move_to_field不检测STATUS_FORBIDDEN，若该炎属性怪兽受「禁止令」等禁止状态影响仍会被错误置入场上，违背官方裁定（fid=10758）。应在s.filter2中补充not c:IsForbidden()并在处理时复查
		and Duel.MoveToField(tc,tp,tc:GetOwner(),LOCATION_SZONE,POS_FACEUP,true) then
		-- 那只怪兽当作永续魔法卡使用（通过不可无效的单体EFFECT_CHANGE_TYPE将其种类改为永续魔法，离场或里侧表示时重置）
		local e1=Effect.CreateEffect(c)
		e1:SetCode(EFFECT_CHANGE_TYPE)
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
		e1:SetReset(RESET_EVENT+RESETS_STANDARD-RESET_TURN_SET)
		e1:SetValue(TYPE_SPELL+TYPE_CONTINUOUS)
		tc:RegisterEffect(e1)
		if c:IsRelateToEffect(e) then
			-- 若这张卡自身仍与本效果关联，则将其以表侧表示特殊召唤到自己场上
			Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
		end
	end
end
